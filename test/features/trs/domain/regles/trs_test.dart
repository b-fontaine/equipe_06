// Tests des règles 4 à 6 : performance, qualité, TRS et cas limites.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/declaration.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/quart.dart';
import 'package:projet_fil_rouge/features/trs/domain/regles/disponibilite.dart';
import 'package:projet_fil_rouge/features/trs/domain/regles/trs.dart';

Declaration declaration(int produites, int rebutees, [int cycleS = 25]) =>
    Declaration(
      piecesProduites: produites,
      piecesRebutees: rebutees,
      tempsCycleIdealS: cycleS,
    );

void main() {
  const temps = (
    requis: Duration(minutes: 450),
    marche: Duration(minutes: 390),
  );

  group('performance, qualité et TRS', () {
    final cas = [
      (
        nom: 'quart courant',
        declarations: [declaration(800, 20)],
        performance: 855,
        plafonnee: false,
        qualite: 975,
        trs: 722,
      ),
      (
        nom: 'performance plafonnée à 100 %, le TRS suit le plafond',
        declarations: [declaration(1000, 0)],
        performance: 1000,
        plafonnee: true,
        qualite: 1000,
        trs: 867,
      ),
      (
        nom: 'deux ordres de fabrication avec leurs temps de cycle',
        declarations: [declaration(400, 10), declaration(300, 10, 32)],
        performance: 838,
        plafonnee: false,
        qualite: 971,
        trs: 705,
      ),
      (
        nom: 'demi dixième de qualité arrondi vers le haut',
        declarations: [declaration(2000, 1, 1)],
        performance: 85,
        plafonnee: false,
        qualite: 1000,
        trs: 74,
      ),
    ];

    for (final c in cas) {
      test(c.nom, () {
        final r = calculerTrs(temps, c.declarations);

        expect(r.performance, c.performance);
        expect(r.performancePlafonnee, c.plafonnee);
        expect(r.qualite, c.qualite);
        expect(r.trs, c.trs);
      });
    }
  });

  // Règle 6 de l'énoncé : le TRS vaut 0 dans ces deux cas ; il n'est non calculable que
  // si le temps requis est nul.
  test('sans pièce produite : qualité et TRS à 0', () {
    for (final declarations in [
      <Declaration>[],
      [declaration(0, 0)],
    ]) {
      final r = calculerTrs(temps, declarations);

      expect((r.performance, r.qualite, r.trs), (0, 0, 0));
    }
  });

  test('temps de marche nul : performance et TRS à 0', () {
    final r = calculerTrs(
      (requis: const Duration(minutes: 450), marche: Duration.zero),
      [declaration(10, 0)],
    );

    expect(r.performance, 0);
    expect(r.performancePlafonnee, isFalse);
    expect(r.qualite, 1000);
    expect(r.trs, 0);
  });

  test('temps requis nul : rien n’est calculable', () {
    final r = calculerTrs(
      (requis: Duration.zero, marche: Duration.zero),
      [declaration(10, 0)],
    );

    expect((r.performance, r.qualite, r.trs), (null, null, null));
  });

  test('la nuit du changement d’heure d’octobre 2026 dure 540 minutes', () {
    // 21:00 à 05:00 à Paris, du 24 au 25 octobre.
    final nuit = Quart(
      debutUtc: DateTime.utc(2026, 10, 24, 19),
      finUtc: DateTime.utc(2026, 10, 25, 4),
    );

    expect(calculerTemps(nuit, []).requis, const Duration(minutes: 540));
  });
}
