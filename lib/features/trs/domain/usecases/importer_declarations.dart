// Cas d'usage : importer des déclarations de production depuis un fichier CSV.
import '../entities/declaration.dart';
import '../entities/saisie_refusee.dart';
import '../repositories/campagne_repository.dart';
import '../../../../core/domain/roles/utilisateur_courant.dart';
import '../roles/garde_trs.dart';
import '../services/lecteur_csv.dart';

/// Motifs de rejet de l'énoncé, plus `of_inconnu` (que l'énoncé ne prévoit pas).
enum MotifRejet {
  quantiteInvalide('quantite_invalide'),
  declarationEnDouble('declaration_en_double'),
  posteInconnu('poste_inconnu'),
  rebutsSuperieursProduites('rebuts_superieurs_produites'),
  quartInconnu('quart_inconnu'),
  ofInconnu('of_inconnu');

  const MotifRejet(this.code);

  final String code;
}

typedef Rejet = ({int ligne, MotifRejet motif});
typedef RapportImport = ({int importees, List<Rejet> rejets});

class ImporterDeclarations {
  ImporterDeclarations(
    this._repository,
    this._lecteur, {
    UtilisateurCourant? utilisateur,
  }) : _utilisateur = utilisateur ?? utilisateurParDefaut();

  static const colonnes = {
    'poste',
    'quart_debut_utc',
    'numero_of',
    'pieces_produites',
    'pieces_rebutees',
  };

  /// 200 Ko, limite de l'énoncé.
  static const tailleMaxCaracteres = 200 * 1024;

  final CampagneRepository _repository;
  final LecteurCsv _lecteur;
  final UtilisateurCourant _utilisateur;

  /// Les lignes valides sont importées, les autres reviennent avec leur motif.
  Future<RapportImport> call(String contenu) async {
    gardeResponsable.verifier(_utilisateur);
    if (contenu.length > tailleMaxCaracteres) {
      throw const SaisieRefusee('Fichier refusé : plus de 200 Ko.');
    }
    final fichier = _lecteur.lire(contenu);
    final manquantes = colonnes.difference(fichier.colonnes);
    if (manquantes.isNotEmpty) {
      throw SaisieRefusee('colonnes_manquantes : ${manquantes.join(', ')}');
    }

    final campagne = await _repository.lire();
    final postes = {for (final p in campagne.postes) p.code: p.id};
    final ordres = {for (final o in campagne.ordres) o.numero: o};
    final quarts = {
      for (final f in campagne.fiches) (f.posteId, f.quart.debutUtc): f.id,
    };
    final dejaDeclarees = {
      for (final f in campagne.fiches)
        for (final d in f.declarations) (f.id, d.ordreId),
    };

    final acceptees = <DeclarationDeQuart>[];
    final rejets = <Rejet>[];
    for (final (:numero, :valeurs) in fichier.lignes) {
      void rejeter(MotifRejet motif) =>
          rejets.add((ligne: numero, motif: motif));

      final posteId = postes[valeurs['poste']];
      if (posteId == null) {
        rejeter(MotifRejet.posteInconnu);
        continue;
      }
      // Sans « Z », l'heure serait lue dans le fuseau du navigateur : aucun quart trouvé.
      final debut = DateTime.tryParse(valeurs['quart_debut_utc']!);
      final quartId = debut != null && debut.isUtc
          ? quarts[(posteId, debut)]
          : null;
      if (quartId == null) {
        rejeter(MotifRejet.quartInconnu);
        continue;
      }
      final ordre = ordres[valeurs['numero_of']];
      if (ordre == null) {
        rejeter(MotifRejet.ofInconnu);
        continue;
      }
      final produites = _entier(valeurs['pieces_produites']!);
      final rebutees = _entier(valeurs['pieces_rebutees']!);
      if (produites == null || rebutees == null) {
        rejeter(MotifRejet.quantiteInvalide);
        continue;
      }
      if (rebutees > produites) {
        rejeter(MotifRejet.rebutsSuperieursProduites);
        continue;
      }
      if (!dejaDeclarees.add((quartId, ordre.id))) {
        rejeter(MotifRejet.declarationEnDouble);
        continue;
      }
      acceptees.add((
        quartId: quartId,
        declaration: Declaration(
          piecesProduites: produites,
          piecesRebutees: rebutees,
          tempsCycleIdealS: ordre.tempsCycleIdealS,
          ordreId: ordre.id,
        ),
      ));
    }
    await _repository.enregistrerDeclarations(acceptees);
    return (importees: acceptees.length, rejets: rejets);
  }

  /// Entier positif ou nul, écrit en chiffres seulement (sept au plus).
  static int? _entier(String texte) =>
      RegExp(r'^\d{1,7}$').hasMatch(texte) ? int.parse(texte) : null;
}
