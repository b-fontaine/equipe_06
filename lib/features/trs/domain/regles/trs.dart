// Règles 4 à 6 : performance (plafonnée à 100 %), qualité et TRS d'un quart.
import '../entities/declaration.dart';
import 'disponibilite.dart';
import 'dixiemes.dart';

/// Valeurs en dixièmes de point de pourcentage ; nul = non calculable.
typedef Trs = ({
  int? performance,
  bool performancePlafonnee,
  int? qualite,
  int? trs,
});

/// Performance = temps idéal des pièces produites / temps de marche, plafonnée
/// à 1. Qualité = pièces bonnes / pièces produites. TRS = D × P × Q, calculé
/// sur les fractions exactes.
/// Cas limites de l'énoncé : temps requis nul, rien n'est calculable ; sinon, temps de
/// marche nul (P) ou aucune pièce produite (Q) valent 0, et le TRS aussi.
Trs calculerTrs(Temps temps, List<Declaration> declarations) {
  var produites = 0;
  var bonnes = 0;
  var ideal = Duration.zero;
  for (final d in declarations) {
    produites += d.piecesProduites;
    bonnes += d.piecesProduites - d.piecesRebutees;
    ideal += Duration(seconds: d.tempsCycleIdealS) * d.piecesProduites;
  }

  final marcheCalculable = temps.marche > Duration.zero;
  final plafonnee = marcheCalculable && ideal > temps.marche;
  final idealRetenu = BigInt.from(
    (plafonnee ? temps.marche : ideal).inMicroseconds,
  );
  final n = BigInt.from(produites);
  final g = BigInt.from(bonnes);

  int? ouZero(int? valeur) => temps.requis > Duration.zero ? valeur ?? 0 : null;

  return (
    performance: ouZero(
      enDixiemes(idealRetenu, BigInt.from(temps.marche.inMicroseconds)),
    ),
    performancePlafonnee: plafonnee,
    qualite: ouZero(enDixiemes(g, n)),
    // D × P × Q = (M/R) × (I/M) × (G/N) = (I × G) / (R × N).
    trs: ouZero(
      marcheCalculable
          ? enDixiemes(
              idealRetenu * g,
              BigInt.from(temps.requis.inMicroseconds) * n,
            )
          : null,
    ),
  );
}
