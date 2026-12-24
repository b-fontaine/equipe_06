// Cas d'usage : consulter une table de la base d'essai.
import '../../../../core/domain/roles/utilisateur_courant.dart';
import '../repositories/base_essai.dart';
import '../roles/garde_trs.dart';
import '../services/lecteur_csv.dart';

class ConsulterBaseEssai {
  ConsulterBaseEssai(
    this._base,
    this._lecteur, {
    UtilisateurCourant? utilisateur,
  }) : _utilisateur = utilisateur ?? utilisateurParDefaut();

  final BaseEssai _base;
  final LecteurCsv _lecteur;
  final UtilisateurCourant _utilisateur;

  /// Les lignes de [table], par colonne. Réservé au responsable ; lève AccesRefuse sinon.
  Future<List<Map<String, String>>> call(TableEssai table) async {
    gardeResponsable.verifier(_utilisateur);
    final contenu = await _base.lire(table);
    return [for (final l in _lecteur.lire(contenu).lignes) l.valeurs];
  }
}
