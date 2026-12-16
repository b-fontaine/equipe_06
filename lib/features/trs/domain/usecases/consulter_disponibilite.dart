// Cas d'usage : consulter la disponibilité et le TRS du quart.
import '../regles/disponibilite.dart';
import '../regles/trs.dart';
import '../repositories/quarts_repository.dart';

/// [trs] est nul quand le quart n'a aucune déclaration de production.
typedef Disponibilite = ({
  Duration requis,
  Duration marche,
  int? dixiemes,
  Trs? trs,
});

class ConsulterDisponibilite {
  ConsulterDisponibilite(this._repository);

  final QuartsRepository _repository;

  Future<Disponibilite> call() async {
    final (:quart, :arrets, :declarations) = await _repository.quartConsulte();
    final temps = calculerTemps(quart, arrets);
    return (
      requis: temps.requis,
      marche: temps.marche,
      dixiemes: disponibiliteEnDixiemes(temps),
      trs: declarations.isEmpty ? null : calculerTrs(temps, declarations),
    );
  }
}
