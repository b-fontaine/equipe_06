// Cas d'usage : choisir le poste de l'opérateur simulé (sans compte ni mot de passe).
import '../../../../core/domain/roles/utilisateur_courant.dart';

class ChoisirPoste {
  ChoisirPoste(this._utilisateur);

  final UtilisateurCourantSimule _utilisateur;

  /// Nul pour le responsable, qui n'a pas de poste.
  void call(int? posteId) => _utilisateur.posteId = posteId;
}
