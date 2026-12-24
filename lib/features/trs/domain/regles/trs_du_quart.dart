// Règle complète du TRS d'un quart : règles 1 à 6 de l'énoncé.
import '../entities/arret.dart';
import '../entities/declaration.dart';
import '../entities/quart.dart';
import 'disponibilite.dart';
import 'trs.dart';

/// Pourcentages en dixièmes de point (867 pour 86,7 %) ; nul = non calculable.
typedef TrsDuQuart = ({
  Duration ouverture,
  Duration requis,
  Duration marche,
  int? disponibilite,
  int? performance,
  bool performancePlafonnee,
  int? qualite,
  int? trs,
});

TrsDuQuart calculerTrsDuQuart(
  Quart quart,
  List<Declaration> declarations,
  List<Arret> arrets,
) {
  final temps = calculerTemps(quart, arrets);
  final calcul = calculerTrs(temps, declarations);
  return (
    ouverture: quart.finUtc.difference(quart.debutUtc),
    requis: temps.requis,
    marche: temps.marche,
    disponibilite: disponibiliteEnDixiemes(temps),
    performance: calcul.performance,
    performancePlafonnee: calcul.performancePlafonnee,
    qualite: calcul.qualite,
    trs: calcul.trs,
  );
}
