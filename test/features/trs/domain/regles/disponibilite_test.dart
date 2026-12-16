// Tests unitaires des règles 2 et 3 : temps requis, temps de marche, disponibilité.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/arret.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/quart.dart';
import 'package:projet_fil_rouge/features/trs/domain/regles/disponibilite.dart';

/// Instant du 6 octobre 2026 (UTC), à [minutes] minutes du début du quart (04:00).
DateTime t(int minutes) =>
    DateTime.utc(2026, 10, 6, 4).add(Duration(minutes: minutes));

Arret arret(CategorieArret categorie, int debutMin, int finMin) =>
    Arret(categorie: categorie, debutUtc: t(debutMin), finUtc: t(finMin));

void main() {
  final quart = Quart(debutUtc: t(0), finUtc: t(480));

  group('temps requis, temps de marche et disponibilité', () {
    final cas = [
      (
        nom: 'sans arrêt',
        arrets: <Arret>[],
        requisMin: 480,
        marcheMin: 480,
        dixiemes: 1000,
      ),
      (
        nom: 'pause, panne et changement de série',
        arrets: [
          arret(CategorieArret.pause, 120, 150),
          arret(CategorieArret.panne, 180, 225),
          arret(CategorieArret.changementSerie, 300, 315),
        ],
        requisMin: 450,
        marcheMin: 390,
        dixiemes: 867,
      ),
      (
        nom: 'arrêt tronqué à la fin du quart (demi arrondi vers le haut)',
        arrets: [arret(CategorieArret.panne, 450, 510)],
        requisMin: 480,
        marcheMin: 450,
        dixiemes: 938,
      ),
      (
        nom: 'arrêt tronqué au début du quart',
        arrets: [arret(CategorieArret.panne, -30, 30)],
        requisMin: 480,
        marcheMin: 450,
        dixiemes: 938,
      ),
      (
        nom: 'arrêt entièrement hors du quart',
        arrets: [arret(CategorieArret.panne, 500, 560)],
        requisMin: 480,
        marcheMin: 480,
        dixiemes: 1000,
      ),
      (
        nom: 'maintenance préventive et étalonnage sont planifiés',
        arrets: [
          arret(CategorieArret.maintenancePreventive, 0, 30),
          arret(CategorieArret.etalonnage, 30, 60),
        ],
        requisMin: 420,
        marcheMin: 420,
        dixiemes: 1000,
      ),
    ];

    for (final c in cas) {
      test(c.nom, () {
        final temps = calculerTemps(quart, c.arrets);

        expect(temps.requis, Duration(minutes: c.requisMin));
        expect(temps.marche, Duration(minutes: c.marcheMin));
        expect(disponibiliteEnDixiemes(temps), c.dixiemes);
      });
    }
  });

  test('un quart entièrement planifié a une disponibilité non calculable', () {
    final temps = calculerTemps(quart, [arret(CategorieArret.pause, 0, 480)]);

    expect(temps.requis, Duration.zero);
    expect(disponibiliteEnDixiemes(temps), isNull);
  });
}
