// Règles 2 et 3 : temps requis, temps de marche et disponibilité d'un quart.
import '../entities/arret.dart';
import '../entities/quart.dart';
import 'dixiemes.dart';

typedef Temps = ({Duration requis, Duration marche});

/// Temps requis (quart moins arrêts planifiés) et temps de marche (requis moins les autres arrêts).
/// Chaque arrêt est tronqué aux bornes du quart. Une minute couverte par plusieurs arrêts qui se
/// chevauchent n'est comptée qu'une fois : on prend l'union des intervalles.
Temps calculerTemps(Quart quart, List<Arret> arrets) {
  final planifies = <(DateTime, DateTime)>[];
  final tous = <(DateTime, DateTime)>[];
  for (final arret in arrets) {
    final debut = arret.debutUtc.isAfter(quart.debutUtc)
        ? arret.debutUtc
        : quart.debutUtc;
    final fin = arret.finUtc.isBefore(quart.finUtc)
        ? arret.finUtc
        : quart.finUtc;
    if (!fin.isAfter(debut)) continue;
    tous.add((debut, fin));
    if (arret.categorie.planifie) planifies.add((debut, fin));
  }
  final duree = quart.finUtc.difference(quart.debutUtc);
  return (
    requis: duree - _dureeUnion(planifies),
    marche: duree - _dureeUnion(tous),
  );
}

/// Durée couverte par au moins un intervalle, sans compter deux fois une même minute.
Duration _dureeUnion(List<(DateTime, DateTime)> intervalles) {
  if (intervalles.isEmpty) return Duration.zero;
  final trie = [...intervalles]..sort((a, b) => a.$1.compareTo(b.$1));
  var total = Duration.zero;
  var (debutCourant, finCourante) = trie.first;
  for (final (debut, fin) in trie.skip(1)) {
    if (debut.isAfter(finCourante)) {
      total += finCourante.difference(debutCourant);
      debutCourant = debut;
      finCourante = fin;
    } else if (fin.isAfter(finCourante)) {
      finCourante = fin;
    }
  }
  return total + finCourante.difference(debutCourant);
}

/// Disponibilité en dixièmes de point de pourcentage (867 pour 86,7 %), les
/// demis arrondis vers le haut, en arithmétique entière. Nul si non calculable.
int? disponibiliteEnDixiemes(Temps temps) => enDixiemes(
  BigInt.from(temps.marche.inMicroseconds),
  BigInt.from(temps.requis.inMicroseconds),
);
