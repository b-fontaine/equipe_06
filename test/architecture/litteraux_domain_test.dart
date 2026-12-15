import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../helpers/litteraux_interdits.dart';

void main() {
  group('détecteur de littéraux 60 et 3600 (données fictives)', () {
    test('repère 60 et 3600 dans du code', () {
      expect(litterauxInterdits('final s = minutes * 60;'), [60]);
      expect(litterauxInterdits('final s = heures * 3600;'), [3600]);
      expect(litterauxInterdits('a(60, 3600);'), [60, 3600]);
    });

    test('repère aussi les formes décimales 60.0 et 3600.0', () {
      expect(litterauxInterdits('final x = 60.0; final y = 3600.00;'), [
        60,
        3600,
      ]);
    });

    test('ignore les nombres voisins', () {
      expect(
        litterauxInterdits('x = 160 + 600 + 36000 + 0.60 + 60.5 + a60;'),
        isEmpty,
      );
    });

    test('ignore commentaires et chaînes', () {
      const src = '''
// 60 secondes
/* 3600 secondes
   sur plusieurs lignes : 60 */
final a = 'il y a 60 minutes';
final b = "3600";
final c = 7;
''';
      expect(litterauxInterdits(src), isEmpty);
    });

    test('repère un littéral placé après un commentaire sur la même ligne', () {
      expect(litterauxInterdits('final s = 1; // ok\nfinal t = 60;'), [60]);
    });
  });

  group('architecture : couche domain', () {
    test('aucun littéral 60 ou 3600 dans lib/**/domain/', () {
      final fichiers = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) {
            final chemin = f.path.replaceAll(r'\', '/');
            return chemin.endsWith('.dart') && chemin.contains('/domain/');
          })
          .toList();

      // Garde : le parcours ne doit pas passer « à vide » (mauvais dossier).
      final chemins = [for (final f in fichiers) f.path.replaceAll(r'\', '/')];
      expect(chemins, isNotEmpty);
      expect(
        chemins,
        containsAll([
          'lib/core/domain/roles/role.dart',
          'lib/features/jets/domain/usecases/lancer_un_de.dart',
        ]),
      );

      final violations = <String>[];
      for (final f in fichiers) {
        final trouves = litterauxInterdits(f.readAsStringSync());
        if (trouves.isNotEmpty) {
          violations.add('${f.path} : $trouves');
        }
      }
      expect(
        violations,
        isEmpty,
        reason: 'Utiliser lib/core/unites.dart au lieu de 60 ou 3600.',
      );
    });
  });
}
