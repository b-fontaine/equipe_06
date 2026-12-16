// Hook PostToolUse : lance `flutter test` après chaque modification de code.
// Le test porte sur la décision (faut-il lancer la suite ?) et sur le résumé
// d'un échec ; le lancement de `flutter test` lui-même se vérifie en usage réel.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/hook_post_edition.dart';

String _appel(String? chemin, {String outil = 'Edit', String? evenement}) =>
    jsonEncode({
      'hook_event_name': evenement ?? 'PostToolUse',
      'cwd': r'C:\projet',
      'tool_name': outil,
      'tool_input': {'file_path': ?chemin},
    });

void main() {
  group('lance la suite complète après une modification de code', () {
    for (final chemin in [
      r'C:\projet\lib\core\unites.dart',
      '/projet/lib/features/trs/domain/regles/disponibilite.dart',
      r'C:\projet\test\features\trs\domain\regles\disponibilite_test.dart',
      '/projet/tool/garde_fou_claude.dart',
      '/projet/test/scenarios/trs.feature',
      r'C:\projet\pubspec.yaml',
      'lib/app.dart',
      // Windows ne distingue pas les majuscules des minuscules dans un chemin.
      r'C:\projet\LIB\App.dart',
      r'C:\projet\PUBSPEC.YAML',
      '/projet/Test/scenarios/trs.FEATURE',
    ]) {
      test('lance pour « $chemin »', () {
        expect(doitLancerLesTests(_appel(chemin)), isTrue);
      });
    }

    for (final outil in ['Edit', 'Write', 'MultiEdit']) {
      test('lance après $outil', () {
        expect(
          doitLancerLesTests(_appel('/projet/lib/a.dart', outil: outil)),
          isTrue,
        );
      });
    }
  });

  group('ne lance rien quand aucun code ne change', () {
    for (final chemin in [
      '/projet/README.md',
      '/projet/JOURNAL.md',
      '/projet/docs/fiche_conformite.md',
      '/projet/.github/workflows/ci.yml',
      '/projet/web/index.html',
      '/projet/lib/assets/donnees.json',
      '/projet/.claude/settings.json',
      '/projet/pubspec.lock',
      r'C:\projet\docs\exemples\declarations_nuit_24_octobre.csv',
    ]) {
      test('ignore « $chemin »', () {
        expect(doitLancerLesTests(_appel(chemin)), isFalse);
      });
    }

    test('ignore un outil qui ne modifie pas de fichier', () {
      expect(
        doitLancerLesTests(_appel('/projet/lib/a.dart', outil: 'Read')),
        isFalse,
      );
    });
  });

  group('un appel illisible ne dispense pas de vérifier', () {
    for (final entree in [
      '',
      'pas du json',
      '[]',
      '{}',
      _appel(null),
      _appel('/projet/lib/a.dart', evenement: 'PreToolUse'),
    ]) {
      test('lance pour « $entree »', () {
        expect(doitLancerLesTests(entree), isTrue);
      });
    }
  });

  group(
    'avec la racine du projet connue, le filtre est ancré à cette racine',
    () {
      const racine = r'C:\projet';

      for (final chemin in [
        r'C:\projet\lib\app.dart',
        r'c:\PROJET\Lib\App.dart',
        'C:/projet/test/scenarios/trs.feature',
        r'C:\projet\pubspec.yaml',
        'lib/app.dart',
        // Hors de la racine : on ne sait pas, donc on vérifie.
        r'D:\autre\lib\a.dart',
      ]) {
        test('lance pour « $chemin »', () {
          expect(doitLancerLesTests(_appel(chemin), racine: racine), isTrue);
        });
      }

      for (final chemin in [
        r'C:\projet\docs\exemples\lib\demo.dart',
        r'C:\projet\docs\exemples\pubspec.yaml',
        r'C:\projet\docs\seance-4\test\exemple.dart',
      ]) {
        test('ignore « $chemin »', () {
          expect(doitLancerLesTests(_appel(chemin), racine: racine), isFalse);
        });
      }

      test('ignore un chemin relatif imbriqué dans docs/', () {
        expect(
          doitLancerLesTests(
            _appel('docs/exemples/lib/demo.dart'),
            racine: racine,
          ),
          isFalse,
        );
      });
    },
  );

  group('racine d’exécution des tests', () {
    test('CLAUDE_PROJECT_DIR est prioritaire', () {
      expect(
        racineDuProjet(_appel('lib/a.dart'), {'CLAUDE_PROJECT_DIR': r'C:\ici'}),
        r'C:\ici',
      );
    });

    test('à défaut, le cwd de l’appel', () {
      expect(racineDuProjet(_appel('lib/a.dart'), {}), r'C:\projet');
      expect(
        racineDuProjet(_appel('lib/a.dart'), {'CLAUDE_PROJECT_DIR': '  '}),
        r'C:\projet',
      );
    });

    test('à défaut, aucune racine (le dossier courant sert)', () {
      expect(racineDuProjet('pas du json', {}), isNull);
    });
  });

  group('résumé d’un échec', () {
    test('garde la fin de la sortie, là où se trouve l’échec', () {
      final sortie = [
        for (var i = 1; i <= 200; i++) 'ligne $i',
        'Some tests failed.',
      ].join('\n');
      final resume = resumeDeLechec(sortie);
      expect(resume, contains('Some tests failed.'));
      expect(resume, contains('ligne 200'));
      expect(resume, isNot(contains('ligne 1\n')));
      expect(resume.split('\n').length, lessThanOrEqualTo(61));
    });

    test('une sortie courte est rendue en entier', () {
      expect(resumeDeLechec('a\nb'), contains('a\nb'));
    });
  });
}
