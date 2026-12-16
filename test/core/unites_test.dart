import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/unites.dart';

void main() {
  group('unités', () {
    test('une minute vaut 60 secondes', () {
      expect(secondesParMinute, 60);
    });

    test('convertit des minutes entières en secondes', () {
      expect(secondesDepuisMinutes(0), 0);
      expect(secondesDepuisMinutes(1), 60);
      expect(secondesDepuisMinutes(390), 23400);
    });

    test('reste exact sur une durée longue (pas de double)', () {
      // 540 min = nuit du changement d'heure (24 au 25 octobre 2026)
      expect(secondesDepuisMinutes(540), 32400);
      expect(secondesDepuisMinutes(540), isA<int>());
    });
  });
}
