// Découpage d'un quart en plages de marche et d'arrêt, et minutes perdues par catégorie.
import '../entities/arret.dart';
import '../entities/campagne.dart';
import '../entities/quart.dart';

/// Catégorie nulle : la machine est en marche.
typedef Plage = ({CategorieArret? categorie, Duration duree});

/// Plages successives du quart, arrêts tronqués à ses bornes. [arrets] est trié par début.
List<Plage> plagesDuQuart(Quart quart, List<Arret> arrets) {
  final plages = <Plage>[];
  var curseur = quart.debutUtc;
  void avancer(CategorieArret? categorie, DateTime jusqua) {
    final fin = jusqua.isAfter(quart.finUtc) ? quart.finUtc : jusqua;
    if (!fin.isAfter(curseur)) return;
    plages.add((categorie: categorie, duree: fin.difference(curseur)));
    curseur = fin;
  }

  for (final arret in arrets) {
    avancer(null, arret.debutUtc);
    avancer(arret.categorie, arret.finUtc);
  }
  avancer(null, quart.finUtc);
  return plages;
}

/// Arrêts non planifiés des [fiches], du plus long au plus court (Pareto).
List<({CategorieArret categorie, Duration duree})> pertesParCategorie(
  Iterable<FicheQuart> fiches,
) {
  final totaux = <CategorieArret, Duration>{};
  for (final f in fiches) {
    for (final (:categorie, :duree) in plagesDuQuart(f.quart, f.arrets)) {
      if (categorie == null || categorie.planifie) continue;
      totaux[categorie] = (totaux[categorie] ?? Duration.zero) + duree;
    }
  }
  return [for (final e in totaux.entries) (categorie: e.key, duree: e.value)]
    ..sort((a, b) => b.duree.compareTo(a.duree));
}
