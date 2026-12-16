// Règle complète du TRS d'un quart : règles 1 à 5, puis cas limites de la règle 6 de l'énoncé.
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

/// Temps requis nul : rien n'est calculable. Temps de marche nul : D = P = 0.
/// Aucune pièce produite : Q = 0. Dans ces deux derniers cas, le TRS vaut 0.
TrsDuQuart calculerTrsDuQuart(
  Quart quart,
  List<Declaration> declarations,
  List<Arret> arrets,
) {
  final temps = calculerTemps(quart, arrets);
  final calcul = calculerTrs(temps, declarations);
  final calculable = temps.requis > Duration.zero;
  int? ouZero(int? valeur) => calculable ? valeur ?? 0 : null;
  return (
    ouverture: quart.finUtc.difference(quart.debutUtc),
    requis: temps.requis,
    marche: temps.marche,
    disponibilite: disponibiliteEnDixiemes(temps),
    performance: ouZero(calcul.performance),
    performancePlafonnee: calcul.performancePlafonnee,
    qualite: ouZero(calcul.qualite),
    trs: ouZero(calcul.trs),
  );
}
