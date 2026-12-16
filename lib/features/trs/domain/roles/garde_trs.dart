// Qui peut faire quoi dans la TRS : le responsable tout, l'opérateur ajouter sur son poste.
import '../../../../core/domain/roles/require_role.dart';
import '../../../../core/domain/roles/role.dart';
import '../../../../core/domain/roles/utilisateur_courant.dart';
import '../entities/saisie_refusee.dart';

/// Corriger, supprimer, importer, créer un quart ou un OF, exporter : réservé au responsable.
const gardeResponsable = RequireRole({Role.responsable});

/// Utilisateur par défaut des cas d'usage quand l'appelant n'en fournit pas (tests, scripts) :
/// le responsable, pour ne rien bloquer. L'application fournit toujours l'utilisateur réel.
UtilisateurCourant utilisateurParDefaut() =>
    UtilisateurCourantSimule(role: Role.responsable);

/// Ajouter un arrêt ou des pièces sur [posteId] : le responsable partout, l'opérateur sur son poste.
void verifierSaisieSurPoste(UtilisateurCourant utilisateur, int posteId) {
  if (utilisateur.role == Role.responsable) return;
  if (utilisateur.role == Role.operateur && utilisateur.posteId == posteId) {
    return;
  }
  throw const SaisieRefusee('Un opérateur ne saisit que sur son poste.');
}
