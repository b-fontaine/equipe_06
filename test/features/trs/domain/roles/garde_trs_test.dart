// Refus d'accès de la TRS : le responsable tout, l'opérateur ajouter sur son poste seulement.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/domain/roles/require_role.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/arret.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/campagne.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/declaration.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/quart.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/saisie_refusee.dart';
import 'package:projet_fil_rouge/features/trs/domain/repositories/campagne_repository.dart';
import 'package:projet_fil_rouge/features/trs/domain/roles/garde_trs.dart';
import 'package:projet_fil_rouge/features/trs/domain/usecases/creer_ordre.dart';
import 'package:projet_fil_rouge/features/trs/domain/usecases/creer_quart.dart';
import 'package:projet_fil_rouge/features/trs/domain/usecases/enregistrer_arret.dart';
import 'package:projet_fil_rouge/features/trs/domain/usecases/enregistrer_declaration.dart';
import 'package:projet_fil_rouge/features/trs/data/base_essai_fichiers.dart';
import 'package:projet_fil_rouge/features/trs/data/lecteur_csv_texte.dart';
import 'package:projet_fil_rouge/features/trs/domain/repositories/base_essai.dart';
import 'package:projet_fil_rouge/features/trs/domain/usecases/consulter_base_essai.dart';
import 'package:projet_fil_rouge/features/trs/domain/usecases/exporter_trs.dart';
import 'package:projet_fil_rouge/features/trs/domain/usecases/supprimer_arret.dart';

/// Dépôt factice : compte les écritures, sans base de données.
class _Depot implements CampagneRepository {
  int ecritures = 0;

  @override
  Future<Campagne> lire() async => throw UnimplementedError();
  @override
  Future<void> reinitialiser() async => ecritures++;
  @override
  Future<void> creerQuart(int posteId, Quart quart) async => ecritures++;
  @override
  Future<void> creerOrdre({
    required String numero,
    required String produit,
    required int quantiteLancee,
    required int tempsCycleIdealS,
  }) async => ecritures++;
  @override
  Future<void> enregistrerArret(int quartId, Arret arret) async => ecritures++;
  @override
  Future<void> supprimerArret(int arretId) async => ecritures++;
  @override
  Future<void> enregistrerDeclarations(List<DeclarationDeQuart> lignes) async =>
      ecritures++;
  @override
  Future<int> creerPoste({
    required String code,
    required String nom,
    required String machine,
  }) async => ecritures++;
  @override
  Future<void> modifierPoste(
    int posteId, {
    required String nom,
    required String machine,
  }) async => ecritures++;
  @override
  Future<void> supprimerPoste(int posteId) async => ecritures++;
  @override
  Future<void> supprimerQuart(int quartId) async => ecritures++;
  @override
  Future<void> modifierOrdre(
    int ordreId, {
    required String produit,
    required int quantiteLancee,
    required int tempsCycleIdealS,
  }) async => ecritures++;
  @override
  Future<void> supprimerOrdre(int ordreId) async => ecritures++;
  @override
  Future<void> supprimerDeclaration(int quartId, int ordreId) async =>
      ecritures++;
}

UtilisateurCourant _utilisateur(Role role, {int? poste}) =>
    UtilisateurCourantSimule(role: role, posteId: poste);

final _quart = Quart(
  debutUtc: DateTime.utc(2026, 10, 6, 6),
  finUtc: DateTime.utc(2026, 10, 6, 14),
);

final _fiche = FicheQuart(
  id: 1,
  posteId: 2,
  quart: _quart,
  arrets: const [],
  declarations: const [],
);

final _arret = Arret(
  categorie: CategorieArret.panne,
  debutUtc: DateTime.utc(2026, 10, 6, 7),
  finUtc: DateTime.utc(2026, 10, 6, 7, 30),
  commentaire: '',
);

void main() {
  test('la garde responsable refuse à l’opérateur', () {
    expect(
      () => gardeResponsable.verifier(_utilisateur(Role.operateur)),
      throwsA(isA<AccesRefuse>()),
    );
  });

  test('l’opérateur ajoute un arrêt sur son poste', () async {
    final depot = _Depot();
    final enregistrer = EnregistrerArret(
      depot,
      utilisateur: _utilisateur(Role.operateur, poste: 2),
    );
    await enregistrer(_fiche, _arret);
    expect(depot.ecritures, 1);
  });

  test('l’opérateur ne saisit pas sur un autre poste', () async {
    final depot = _Depot();
    final enregistrer = EnregistrerArret(
      depot,
      utilisateur: _utilisateur(Role.operateur, poste: 5),
    );
    await expectLater(
      enregistrer(_fiche, _arret),
      throwsA(isA<SaisieRefusee>()),
    );
    expect(depot.ecritures, 0);
  });

  test('l’opérateur ne peut pas modifier un arrêt existant', () async {
    final depot = _Depot();
    final existant = Arret(
      id: 9,
      categorie: CategorieArret.panne,
      debutUtc: DateTime.utc(2026, 10, 6, 7),
      finUtc: DateTime.utc(2026, 10, 6, 7, 30),
      commentaire: '',
    );
    final enregistrer = EnregistrerArret(
      depot,
      utilisateur: _utilisateur(Role.operateur, poste: 2),
    );
    await expectLater(
      enregistrer(_fiche, existant),
      throwsA(isA<AccesRefuse>()),
    );
    expect(depot.ecritures, 0);
  });

  test('l’opérateur ne peut pas supprimer un arrêt', () async {
    final depot = _Depot();
    await expectLater(
      SupprimerArret(
        depot,
        utilisateur: _utilisateur(Role.operateur, poste: 2),
      )(9),
      throwsA(isA<AccesRefuse>()),
    );
    expect(depot.ecritures, 0);
  });

  test('l’opérateur ne peut pas créer de quart ni d’OF', () async {
    final depot = _Depot();
    final operateur = _utilisateur(Role.operateur, poste: 2);
    await expectLater(
      CreerQuart(depot, utilisateur: operateur)(
        const Campagne(postes: [], ordres: [], fiches: []),
        2,
        _quart,
      ),
      throwsA(isA<AccesRefuse>()),
    );
    await expectLater(
      CreerOrdre(depot, utilisateur: operateur)(
        const Campagne(postes: [], ordres: [], fiches: []),
        numero: 'OF-X',
        produit: 'Produit',
        quantiteLancee: 10,
        tempsCycleIdealS: 30,
      ),
      throwsA(isA<AccesRefuse>()),
    );
    expect(depot.ecritures, 0);
  });

  test('l’opérateur ne peut pas corriger une déclaration existante', () async {
    final depot = _Depot();
    final ficheAvecDeclaration = FicheQuart(
      id: 1,
      posteId: 2,
      quart: _quart,
      arrets: const [],
      declarations: const [
        Declaration(
          piecesProduites: 10,
          piecesRebutees: 0,
          tempsCycleIdealS: 30,
          ordreId: 7,
        ),
      ],
    );
    await expectLater(
      EnregistrerDeclaration(
        depot,
        utilisateur: _utilisateur(Role.operateur, poste: 2),
      )(
        ficheAvecDeclaration,
        const Declaration(
          piecesProduites: 12,
          piecesRebutees: 0,
          tempsCycleIdealS: 30,
          ordreId: 7,
        ),
      ),
      throwsA(isA<AccesRefuse>()),
    );
    expect(depot.ecritures, 0);
  });

  test('la base d’essai est réservée au responsable', () {
    expect(
      ConsulterBaseEssai(
        BaseEssaiFichiers(),
        LecteurCsvTexte(),
        utilisateur: _utilisateur(Role.operateur),
      )(TableEssai.trs),
      throwsA(isA<AccesRefuse>()),
    );
  });

  test('l’export CSV est réservé au responsable', () {
    expect(
      () => ExporterTrs(utilisateur: _utilisateur(Role.operateur))(
        const Campagne(postes: [], ordres: [], fiches: []),
      ),
      throwsA(isA<AccesRefuse>()),
    );
  });

  test(
    'sans utilisateur fourni, les cas d’usage agissent en responsable',
    () async {
      final depot = _Depot();
      await CreerQuart(depot)(
        const Campagne(postes: [], ordres: [], fiches: []),
        2,
        _quart,
      );
      expect(depot.ecritures, 1);
    },
  );
}
