// Cubit de l'écran de la campagne : choix du jour, du poste et du quart, et saisie.
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/heure_de_paris.dart';
import '../domain/entities/arret.dart';
import '../domain/entities/campagne.dart';
import '../domain/entities/declaration.dart';
import '../domain/entities/quart.dart';
import '../domain/entities/saisie_refusee.dart';
import '../domain/usecases/creer_ordre.dart';
import '../domain/usecases/creer_poste.dart';
import '../domain/usecases/modifier_ordre.dart';
import '../domain/usecases/modifier_poste.dart';
import '../domain/usecases/supprimer_declaration.dart';
import '../domain/usecases/supprimer_ordre.dart';
import '../domain/usecases/supprimer_poste.dart';
import '../domain/usecases/supprimer_quart.dart';
import '../domain/usecases/creer_quart.dart';
import '../domain/usecases/enregistrer_arret.dart';
import '../domain/usecases/enregistrer_declaration.dart';
import '../domain/usecases/importer_declarations.dart';
import '../domain/usecases/lire_campagne.dart';
import '../domain/usecases/reinitialiser_donnees.dart';
import '../domain/usecases/supprimer_arret.dart';
import 'campagne_state.dart';

/// Les actions de saisie renvoient le motif du refus, ou nul si tout est enregistré.
class CampagneCubit extends Cubit<CampagneState> {
  CampagneCubit({
    required this._lireCampagne,
    required this._enregistrerArret,
    required this._supprimerArret,
    required this._enregistrerDeclaration,
    required this._creerQuart,
    required this._creerOrdre,
    required this._importerDeclarations,
    required this._creerPoste,
    required this._modifierPoste,
    required this._supprimerPoste,
    required this._supprimerQuart,
    required this._modifierOrdre,
    required this._supprimerOrdre,
    required this._supprimerDeclaration,
    required this._reinitialiserDonnees,
  }) : super(const CampagneChargement());

  /// Premier jour affiché : il contient les quarts de référence de PROJET.md.
  static final jourInitial = DateTime.utc(2026, 10, 6);

  final LireCampagne _lireCampagne;
  final EnregistrerArret _enregistrerArret;
  final SupprimerArret _supprimerArret;
  final EnregistrerDeclaration _enregistrerDeclaration;
  final CreerQuart _creerQuart;
  final CreerOrdre _creerOrdre;
  final ImporterDeclarations _importerDeclarations;
  final CreerPoste _creerPoste;
  final ModifierPoste _modifierPoste;
  final SupprimerPoste _supprimerPoste;
  final SupprimerQuart _supprimerQuart;
  final ModifierOrdre _modifierOrdre;
  final SupprimerOrdre _supprimerOrdre;
  final SupprimerDeclaration _supprimerDeclaration;
  final ReinitialiserDonnees _reinitialiserDonnees;

  Future<void> charger() async {
    emit(const CampagneChargement());
    try {
      final campagne = await _lireCampagne();
      emit(
        CampagnePret(
          campagne: campagne,
          jour: jourInitial,
          posteId: campagne.postes.first.id,
        ),
      );
    } on Exception catch (e) {
      emit(CampagneErreur('Lecture de la campagne impossible : $e'));
    }
  }

  void choisirJour(DateTime jour) => _afficher(jour: jour);

  void choisirPoste(int posteId, {bool parOperateur = false}) {
    if (state case CampagnePret(:final debutUtc)) {
      _afficher(
        posteId: posteId,
        debutUtc: debutUtc,
        posteOperateur: parOperateur ? posteId : null,
      );
    }
  }

  void choisirQuart(DateTime debutUtc) => _afficher(debutUtc: debutUtc);

  Future<String?> enregistrerArret(FicheQuart fiche, Arret arret) =>
      _saisir((_) => _enregistrerArret(fiche, arret));

  Future<String?> supprimerArret(int arretId) =>
      _saisir((_) => _supprimerArret(arretId));

  Future<String?> enregistrerDeclaration(
    FicheQuart fiche,
    Declaration declaration,
  ) => _saisir((_) => _enregistrerDeclaration(fiche, declaration));

  /// Le nouveau quart est affiché aussitôt.
  Future<String?> creerQuart(int posteId, Quart quart) async {
    final motif = await _saisir((c) => _creerQuart(c, posteId, quart));
    if (motif == null) {
      final debut = versParis(quart.debutUtc);
      _afficher(
        jour: DateTime.utc(debut.year, debut.month, debut.day),
        posteId: posteId,
        debutUtc: quart.debutUtc,
      );
    }
    return motif;
  }

  Future<String?> creerOrdre({
    required String numero,
    required String produit,
    required int quantiteLancee,
    required int tempsCycleIdealS,
  }) => _saisir(
    (c) => _creerOrdre(
      c,
      numero: numero,
      produit: produit,
      quantiteLancee: quantiteLancee,
      tempsCycleIdealS: tempsCycleIdealS,
    ),
  );

  /// Gestion (S1). Les motifs de refus sont renvoyés comme pour la saisie.
  Future<String?> creerPoste({
    required String code,
    required String nom,
    required String machine,
  }) => _saisir((_) async {
    await _creerPoste(code: code, nom: nom, machine: machine);
  });

  Future<String?> modifierPoste(
    int posteId, {
    required String nom,
    required String machine,
  }) => _saisir((_) => _modifierPoste(posteId, nom: nom, machine: machine));

  /// Après une suppression réussie, le premier poste restant est affiché si le poste supprimé l'était.
  Future<String?> supprimerPoste(int posteId) async {
    final motif = await _saisir((_) => _supprimerPoste(posteId));
    final actuel = state;
    if (motif == null &&
        actuel is CampagnePret &&
        actuel.posteId == posteId &&
        actuel.campagne.postes.isNotEmpty) {
      _afficher(posteId: actuel.campagne.postes.first.id);
    }
    return motif;
  }

  Future<String?> supprimerQuart(int quartId) =>
      _saisir((_) => _supprimerQuart(quartId));

  Future<String?> modifierOrdre(
    int ordreId, {
    required String produit,
    required int quantiteLancee,
    required int tempsCycleIdealS,
  }) => _saisir(
    (_) => _modifierOrdre(
      ordreId,
      produit: produit,
      quantiteLancee: quantiteLancee,
      tempsCycleIdealS: tempsCycleIdealS,
    ),
  );

  Future<String?> supprimerOrdre(int ordreId) =>
      _saisir((_) => _supprimerOrdre(ordreId));

  Future<String?> supprimerDeclaration(int quartId, int ordreId) =>
      _saisir((_) => _supprimerDeclaration(quartId, ordreId));

  /// Revient aux données et à l'affichage de départ.
  Future<String?> reinitialiser() async {
    final motif = await _saisir((_) => _reinitialiserDonnees());
    if (state case CampagnePret(:final campagne) when motif == null) {
      _afficher(jour: jourInitial, posteId: campagne.postes.first.id);
    }
    return motif;
  }

  /// Rapport de l'import, ou motif du refus du fichier entier.
  Future<({RapportImport? rapport, String? motif})> importer(
    String contenu,
  ) async {
    RapportImport? rapport;
    final motif = await _saisir((_) async {
      rapport = await _importerDeclarations(contenu);
    });
    return (rapport: rapport, motif: motif);
  }

  Future<String?> _saisir(Future<void> Function(Campagne) action) async {
    final actuel = state;
    if (actuel is! CampagnePret) return 'La campagne n’est pas encore chargée.';
    try {
      await action(actuel.campagne);
      _afficher(campagne: await _lireCampagne(), debutUtc: actuel.debutUtc);
      return null;
    } on SaisieRefusee catch (refus) {
      return refus.motif;
    } on Exception catch (e) {
      return 'Enregistrement impossible : $e';
    }
  }

  /// Change ce qui est donné ; sans [debutUtc], le premier quart du jour est choisi.
  void _afficher({
    Campagne? campagne,
    DateTime? jour,
    int? posteId,
    DateTime? debutUtc,
    int? posteOperateur,
  }) {
    if (state case final CampagnePret actuel) {
      emit(
        CampagnePret(
          campagne: campagne ?? actuel.campagne,
          jour: jour ?? actuel.jour,
          posteId: posteId ?? actuel.posteId,
          debutUtc: debutUtc,
          posteOperateur: posteOperateur,
        ),
      );
    }
  }
}
