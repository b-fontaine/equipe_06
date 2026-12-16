// Cas d'usage : déclarer (ou corriger) les pièces d'un quart pour un ordre de fabrication.
// Un opérateur déclare sur son poste ; corriger une déclaration existante est réservé au responsable.
import '../../../../core/domain/roles/utilisateur_courant.dart';
import '../entities/campagne.dart';
import '../entities/declaration.dart';
import '../entities/saisie_refusee.dart';
import '../repositories/campagne_repository.dart';
import '../roles/garde_trs.dart';

class EnregistrerDeclaration {
  EnregistrerDeclaration(this._repository, {UtilisateurCourant? utilisateur})
    : _utilisateur = utilisateur ?? utilisateurParDefaut();

  final CampagneRepository _repository;
  final UtilisateurCourant _utilisateur;

  Future<void> call(FicheQuart fiche, Declaration declaration) async {
    verifierSaisieSurPoste(_utilisateur, fiche.posteId);
    final corrige = fiche.declarations.any(
      (d) => d.ordreId == declaration.ordreId,
    );
    if (corrige) gardeResponsable.verifier(_utilisateur);
    if (declaration.piecesProduites < 0 || declaration.piecesRebutees < 0) {
      throw const SaisieRefusee(
        'Les quantités doivent être positives ou nulles.',
      );
    }
    if (declaration.piecesRebutees > declaration.piecesProduites) {
      throw const SaisieRefusee(
        'Il ne peut pas y avoir plus de rebuts que de pièces produites.',
      );
    }
    await _repository.enregistrerDeclarations([
      (quartId: fiche.id, declaration: declaration),
    ]);
  }
}
