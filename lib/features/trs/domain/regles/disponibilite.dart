// Règles 2 et 3 : temps requis, temps de marche et disponibilité d'un quart.
import '../entities/arret.dart';
import '../entities/quart.dart';
import 'dixiemes.dart';

typedef Temps = ({Duration requis, Duration marche});

/// Temps requis (quart moins arrêts planifiés) et temps de marche (requis
/// moins les autres arrêts). Chaque arrêt est tronqué aux bornes du quart.
// ponytail: les arrêts qui se chevauchent sont comptés deux fois ; fusionner
// les intervalles quand la règle de chevauchement sera fixée.
Temps calculerTemps(Quart quart, List<Arret> arrets) {
  var requis = quart.finUtc.difference(quart.debutUtc);
  var nonPlanifie = Duration.zero;
  for (final arret in arrets) {
    final debut = arret.debutUtc.isAfter(quart.debutUtc)
        ? arret.debutUtc
        : quart.debutUtc;
    final fin = arret.finUtc.isBefore(quart.finUtc)
        ? arret.finUtc
        : quart.finUtc;
    if (!fin.isAfter(debut)) continue;
    if (arret.categorie.planifie) {
      requis -= fin.difference(debut);
    } else {
      nonPlanifie += fin.difference(debut);
    }
  }
  return (requis: requis, marche: requis - nonPlanifie);
}

/// Disponibilité en dixièmes de point de pourcentage (867 pour 86,7 %), les
/// demis arrondis vers le haut, en arithmétique entière. Nul si non calculable.
int? disponibiliteEnDixiemes(Temps temps) => enDixiemes(
  BigInt.from(temps.marche.inMicroseconds),
  BigInt.from(temps.requis.inMicroseconds),
);
