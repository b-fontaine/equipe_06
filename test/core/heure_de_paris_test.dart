// Heure d'été et heure d'hiver à Paris, dont la nuit du 24 au 25 octobre 2026.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/heure_de_paris.dart';

void main() {
  test('06:00 à Paris le 6 octobre 2026 = 04:00 UTC', () {
    expect(depuisParis(2026, 10, 6, 6), DateTime.utc(2026, 10, 6, 4));
    expect(
      versParis(DateTime.utc(2026, 10, 6, 4)),
      DateTime.utc(2026, 10, 6, 6),
    );
  });

  test('la nuit du 24 au 25 octobre 2026 dure 540 minutes', () {
    final debut = depuisParis(2026, 10, 24, 22);
    final fin = depuisParis(2026, 10, 24, 30);
    expect(debut, DateTime.utc(2026, 10, 24, 20));
    expect(fin, DateTime.utc(2026, 10, 25, 5));
    expect(fin.difference(debut).inMinutes, 540);
  });

  test('02:30 existe deux fois cette nuit-là : la première est retenue', () {
    expect(depuisParis(2026, 10, 25, 2, 30), DateTime.utc(2026, 10, 25, 0, 30));
    expect(
      versParis(DateTime.utc(2026, 10, 25, 1, 30)),
      DateTime.utc(2026, 10, 25, 2, 30),
    );
  });

  test('l’heure d’été commence le dernier dimanche de mars', () {
    expect(decalageDeParis(DateTime.utc(2027, 3, 28, 0, 59)).inHours, 1);
    expect(decalageDeParis(DateTime.utc(2027, 3, 28, 1)).inHours, 2);
  });
}
