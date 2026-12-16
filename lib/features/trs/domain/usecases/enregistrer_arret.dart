// Cas d'usage : ajouter ou modifier un arrêt d'un quart.
import '../entities/arret.dart';
import '../entities/campagne.dart';
import '../entities/saisie_refusee.dart';
import '../repositories/campagne_repository.dart';

class EnregistrerArret {
  EnregistrerArret(this._repository);

  final CampagneRepository _repository;

  /// Un arrêt peut dépasser du quart (il sera tronqué au calcul), pas en être absent,
  /// ni chevaucher un autre arrêt : ses minutes seraient comptées deux fois.
  Future<void> call(FicheQuart fiche, Arret arret) async {
    if (!arret.finUtc.isAfter(arret.debutUtc)) {
      throw const SaisieRefusee('La fin de l’arrêt doit être après son début.');
    }
    if (!arret.debutUtc.isBefore(fiche.quart.finUtc) ||
        !arret.finUtc.isAfter(fiche.quart.debutUtc)) {
      throw const SaisieRefusee('Cet arrêt est en dehors du quart.');
    }
    final chevauche = fiche.arrets.any(
      (a) =>
          a.id != arret.id &&
          a.debutUtc.isBefore(arret.finUtc) &&
          a.finUtc.isAfter(arret.debutUtc),
    );
    if (chevauche) {
      throw const SaisieRefusee(
        'Cet arrêt en chevauche un autre : ses minutes seraient comptées deux fois.',
      );
    }
    await _repository.enregistrerArret(fiche.id, arret);
  }
}
