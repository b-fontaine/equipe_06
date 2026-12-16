// Cas d'usage : lire toute la campagne de mesure.
import '../entities/campagne.dart';
import '../repositories/campagne_repository.dart';

class LireCampagne {
  LireCampagne(this._repository);

  final CampagneRepository _repository;

  Future<Campagne> call() => _repository.lire();
}
