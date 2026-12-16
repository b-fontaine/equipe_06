// Cas d'usage : créer un ordre de fabrication (OF) avec son temps de cycle idéal. Réservé au responsable.
import '../../../../core/domain/roles/utilisateur_courant.dart';
import '../entities/campagne.dart';
import '../entities/saisie_refusee.dart';
import '../repositories/campagne_repository.dart';
import '../roles/garde_trs.dart';

class CreerOrdre {
  CreerOrdre(this._repository, {UtilisateurCourant? utilisateur})
    : _utilisateur = utilisateur ?? utilisateurParDefaut();

  final CampagneRepository _repository;
  final UtilisateurCourant _utilisateur;

  Future<void> call(
    Campagne campagne, {
    required String numero,
    required String produit,
    required int quantiteLancee,
    required int tempsCycleIdealS,
  }) async {
    gardeResponsable.verifier(_utilisateur);
    if (numero.trim().isEmpty || produit.trim().isEmpty) {
      throw const SaisieRefusee('Le numéro et le produit sont obligatoires.');
    }
    if (quantiteLancee <= 0 || tempsCycleIdealS <= 0) {
      throw const SaisieRefusee(
        'La quantité et le temps de cycle doivent être supérieurs à zéro.',
      );
    }
    if (campagne.ordres.any((o) => o.numero == numero.trim())) {
      throw SaisieRefusee('L’OF ${numero.trim()} existe déjà.');
    }
    await _repository.creerOrdre(
      numero: numero.trim(),
      produit: produit.trim(),
      quantiteLancee: quantiteLancee,
      tempsCycleIdealS: tempsCycleIdealS,
    );
  }
}
