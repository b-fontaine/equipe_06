import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../helpers/ressources_externes.dart';

void main() {
  group('détecteur de ressources externes (données fictives)', () {
    test('repère un script, une feuille de style et une police externes', () {
      const html = '''
<script src="https://cdn.exemple.test/lib.js"></script>
<link rel="stylesheet" href='https://polices.exemple.test/css'>
<link rel="preconnect" href="https://polices.exemple.test">
<img src="//images.exemple.test/a.png">
''';
      expect(domainesExternes(html), [
        'cdn.exemple.test',
        'polices.exemple.test',
        'polices.exemple.test',
        'images.exemple.test',
      ]);
    });

    test('repère un chargement fait par du JavaScript', () {
      const js = '''
s.src='https://cdn.exemple.test/z.js';
fetch("https://api.exemple.test/x");
import('https://esm.exemple.test/m.js');
''';
      expect(domainesExternes(js), [
        'cdn.exemple.test',
        'api.exemple.test',
        'esm.exemple.test',
      ]);
    });

    test('repère un @import ou un url() externe dans du CSS', () {
      const css = '''
@import url("https://polices.exemple.test/a.css");
.x { background: url(https://images.exemple.test/b.png); }
''';
      expect(domainesExternes(css), [
        'polices.exemple.test',
        'images.exemple.test',
      ]);
    });

    test('ignore chemins relatifs, ancres et simples liens de navigation', () {
      const html = '''
<script src="main.dart.js"></script>
<link rel="manifest" href="manifest.json">
<img src="icons/Icon-192.png">
<a href="https://www.exemple.test/page">lien cliqué par l'utilisateur</a>
<script>const base = "/equipe_06/";</script>
''';
      expect(domainesExternes(html), isEmpty);
    });

    test('un domaine déclaré dans la liste d\'exceptions est toléré', () {
      const html = '<script src="https://cdn.exemple.test/lib.js"></script>';
      expect(domainesExternes(html, autorises: {'cdn.exemple.test'}), isEmpty);
    });
  });

  group('web/ : aucune ressource chargée depuis un site tiers', () {
    test('html, css et js de web/ ne chargent que des fichiers locaux', () {
      final fichiers = Directory('web')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) {
            final chemin = f.path.toLowerCase();
            return chemin.endsWith('.html') ||
                chemin.endsWith('.css') ||
                chemin.endsWith('.js');
          })
          .toList();

      // Garde : le parcours ne doit pas passer « à vide » (mauvais dossier).
      final chemins = [for (final f in fichiers) f.path.replaceAll(r'\', '/')];
      expect(chemins, contains('web/index.html'));

      final violations = <String>[];
      for (final f in fichiers) {
        final trouves = domainesExternes(
          f.readAsStringSync(),
          autorises: domainesAutorises,
        );
        if (trouves.isNotEmpty) {
          violations.add('${f.path} : ${trouves.toSet().toList()}');
        }
      }
      expect(
        violations,
        isEmpty,
        reason:
            'Embarquer la ressource dans web/ ou, après accord de l\'équipe, '
            'déclarer le domaine dans domainesAutorises (test/helpers/'
            'ressources_externes.dart) et dans docs/fiche_conformite.md.',
      );
    });
  });
}
