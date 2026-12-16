// Cas d'usage : supprimer un arrêt saisi par erreur.
import '../repositories/campagne_repository.dart';

class SupprimerArret {
  SupprimerArret(this._repository);

  final CampagneRepository _repository;

  Future<void> call(int arretId) => _repository.supprimerArret(arretId);
}
