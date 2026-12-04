import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/garde_fou_agent.dart' as moteur;
import '../../tool/garde_fou_claude.dart';

String appel(String outil, Map<String, Object?> entree) => jsonEncode({
  'hook_event_name': 'PreToolUse',
  'cwd': '/projet',
  'tool_name': outil,
  'tool_input': entree,
});

void main() {
  String? decision(String entree, {String branche = 'feat/harnais-ci'}) =>
      deciderClaude(entree, brancheCourante: (_) => branche);

  test('les outils de la correspondance existent dans le moteur', () {
    expect(moteur.outilsControles, containsAll(outilsDuMoteurUtilises));
    expect(outilsSurveilles, contains('Bash'));
  });

  group('Bash', () {
    test('une inspection Git passe', () {
      expect(decision(appel('Bash', {'command': 'git status'})), isNull);
    });
    test('une commande qui cite .env est refusée', () {
      expect(
        decision(appel('Bash', {'command': 'cat .env'})),
        contains('.env'),
      );
    });
    test('rm -rf et push forcé sont refusés', () {
      expect(decision(appel('Bash', {'command': 'rm -rf build'})), isNotNull);
      expect(
        decision(appel('Bash', {'command': 'git push --force origin x'})),
        isNotNull,
      );
    });
    test('toute modification sur main est refusée', () {
      expect(
        decision(appel('Bash', {'command': 'flutter test'}), branche: 'main'),
        isNotNull,
      );
    });
  });

  group('lecture, écriture et recherche', () {
    test('lire .env est refusé, lire .env.example passe', () {
      expect(
        decision(appel('Read', {'file_path': '/projet/.env'})),
        contains('.env'),
      );
      expect(
        decision(appel('Read', {'file_path': '/projet/.env.example'})),
        isNull,
      );
    });
    test(
      'écrire dans test/acceptance/ est refusé pour Write, Edit, MultiEdit',
      () {
        for (final outil in ['Write', 'Edit', 'MultiEdit']) {
          expect(
            decision(
              appel(outil, {'file_path': '/projet/test/acceptance/a.feature'}),
            ),
            contains('acceptance'),
            reason: outil,
          );
        }
      },
    );
    test('écrire ailleurs passe', () {
      expect(
        decision(appel('Edit', {'file_path': '/projet/lib/app.dart'})),
        isNull,
      );
    });
    test(
      'Grep vers .env ou avec un glob .env est refusé, Grep dans lib/ passe',
      () {
        expect(
          decision(appel('Grep', {'pattern': 'x', 'path': '/projet/.env'})),
          isNotNull,
        );
        expect(
          decision(appel('Grep', {'pattern': 'x', 'glob': '*.env'})),
          isNotNull,
        );
        expect(
          decision(appel('Grep', {'pattern': 'x', 'path': '/projet/lib'})),
          isNull,
        );
      },
    );
    test('WebFetch file:// vers .env est refusé, une URL web passe', () {
      expect(
        decision(appel('WebFetch', {'url': 'file:///projet/.env'})),
        isNotNull,
      );
      expect(decision(appel('WebFetch', {'url': 'https://dart.dev'})), isNull);
    });
  });

  group('entrées invalides', () {
    test('JSON illisible, événement inattendu ou champ absent : refus', () {
      expect(decision('pas du json'), isNotNull);
      expect(decision(jsonEncode({'tool_name': 'Read'})), isNotNull);
      expect(decision(appel('Read', {})), isNotNull);
      expect(decision(appel('Read', {'file_path': 3})), isNotNull);
    });
    test('un outil non surveillé n’est pas bloqué', () {
      expect(decision(appel('WebSearch', {'query': 'dart'})), isNull);
    });
    test('PowerShell sans commande ou avec un champ non textuel : refus', () {
      expect(decision(appel('PowerShell', {})), isNotNull);
      expect(decision(appel('PowerShell', {'command': '  '})), isNotNull);
      expect(decision(appel('PowerShell', {'command': 3})), isNotNull);
    });
    test('NotebookEdit et Glob sans champ attendu : refus', () {
      expect(decision(appel('NotebookEdit', {})), isNotNull);
      expect(decision(appel('Glob', {'path': 3})), isNotNull);
    });
  });

  group('PowerShell', () {
    String? ps(String commande, {String branche = 'feat/harnais-ci'}) =>
        decision(appel('PowerShell', {'command': commande}), branche: branche);

    test(
      'lire ou citer un .env est refusé, même avec un alias ou la casse',
      () {
        for (final c in [
          'Get-Content .env',
          'gc .\\.ENV.local',
          'type .env',
          'Select-String -Path .env -Pattern x',
        ]) {
          expect(ps(c), contains('.env'), reason: c);
        }
      },
    );
    test('écrire dans test/acceptance/ est refusé', () {
      for (final c in [
        'Set-Content test/acceptance/a.feature x',
        'Remove-Item test\\acceptance\\a.feature',
        'echo x > test/acceptance/a.feature',
      ]) {
        expect(ps(c), isNotNull, reason: c);
      }
    });
    test('suppression récursive, push forcé et pub upgrade sont refusés', () {
      for (final c in [
        'Remove-Item -Recurse -Force build',
        'git push --force origin x',
        'flutter pub upgrade',
      ]) {
        expect(ps(c), isNotNull, reason: c);
      }
    });
    test('les commandes légitimes passent', () {
      for (final c in [
        'git status',
        'flutter test',
        'Get-ChildItem lib',
        'Get-Content lib/main.dart',
        'dart format .',
      ]) {
        expect(ps(c), isNull, reason: c);
      }
    });
    test('sur main, seule l’inspection Git passe', () {
      expect(ps('git status', branche: 'main'), isNull);
      expect(ps('flutter test', branche: 'main'), isNotNull);
    });
  });

  group('NotebookEdit', () {
    test('acceptance et .env sont refusés, ailleurs passe', () {
      expect(
        decision(
          appel('NotebookEdit', {
            'notebook_path': '/projet/test/acceptance/a.ipynb',
          }),
        ),
        contains('acceptance'),
      );
      expect(
        decision(appel('NotebookEdit', {'notebook_path': '/projet/.env'})),
        contains('.env'),
      );
      expect(
        decision(
          appel('NotebookEdit', {'notebook_path': '/projet/docs/a.ipynb'}),
        ),
        isNull,
      );
    });
  });

  group('recherches', () {
    test('Glob visant .env est refusé, Glob de sources passe', () {
      expect(decision(appel('Glob', {'pattern': '**/.env*'})), isNotNull);
      expect(
        decision(appel('Glob', {'pattern': '*', 'path': '/projet/.env'})),
        isNotNull,
      );
      expect(decision(appel('Glob', {'pattern': '**/*.dart'})), isNull);
      expect(decision(appel('Glob', {'pattern': '**/.env.example'})), isNull);
    });
    test('Grep qui couvre la racine sans filtre est refusé', () {
      for (final entree in [
        {'pattern': 'x'},
        {'pattern': 'x', 'path': '/projet'},
        {'pattern': 'x', 'path': '/projet/'},
        {'pattern': 'x', 'path': '.'},
        {'pattern': 'x', 'path': '/'},
        {'pattern': 'x', 'path': '\\projet'},
        {'pattern': 'x', 'glob': ' '},
      ]) {
        expect(
          decision(appel('Grep', entree)),
          contains('trop large'),
          reason: '$entree',
        );
      }
    });
    test('Grep dont le glob peut atteindre un fichier .env est refusé', () {
      for (final glob in [
        '*',
        '**',
        '**/*',
        '.en*',
        '.en?',
        '{.,}env*',
        '!*.md',
      ]) {
        expect(
          decision(appel('Grep', {'pattern': 'x', 'glob': glob})),
          contains('trop large'),
          reason: glob,
        );
      }
    });
    test('Grep ciblé ou filtré passe', () {
      for (final entree in [
        {'pattern': 'x', 'path': '/projet/lib'},
        {'pattern': 'x', 'path': 'lib'},
        {'pattern': 'x', 'path': '/projet/test/tool'},
        {'pattern': 'x', 'glob': '*.dart'},
        {'pattern': 'x', 'path': '/projet', 'type': 'dart'},
      ]) {
        expect(decision(appel('Grep', entree)), isNull, reason: '$entree');
      }
    });
  });

  group('configuration du dépôt', () {
    Map<String, dynamic> json(String chemin) =>
        jsonDecode(File(chemin).readAsStringSync()) as Map<String, dynamic>;

    test(
      'settings.json refuse .env, acceptance et les commandes PowerShell',
      () {
        final permissions = json('.claude/settings.json')['permissions'] as Map;
        final deny = (permissions['deny'] as List).cast<String>();
        expect(
          deny,
          containsAll([
            'Read(./.env)',
            'Read(**/.env)',
            'Edit(/test/acceptance/**)',
            'Bash(*.env*)',
            'PowerShell(*.env*)',
            'PowerShell(git push --force*)',
            'PowerShell(flutter pub upgrade*)',
          ]),
        );
      },
    );
    test('settings.json demande confirmation pour modifier le harnais', () {
      final permissions = json('.claude/settings.json')['permissions'] as Map;
      expect(
        (permissions['ask'] as List).cast<String>(),
        containsAll([
          'Edit(/tool/garde_fou_*)',
          'Edit(/.claude/settings.json)',
          'Edit(/.codex/**)',
        ]),
      );
    });
    test('le hook local couvre tous les outils et bloque en cas d’échec', () {
      final local = File('.claude/settings.local.json');
      if (!local.existsSync()) return; // fichier local non partagé (gitignoré)
      final groupe = (json(local.path)['hooks'] as Map)['PreToolUse'][0] as Map;
      final matcher = groupe['matcher'] as String;
      for (final outil in outilsSurveilles) {
        expect(
          RegExp(
            '^(?:$matcher)'
            r'$',
          ).hasMatch(outil),
          isTrue,
          reason: outil,
        );
      }
      final hook = (groupe['hooks'] as List)[0] as Map;
      expect(hook['onFailure'], 'block');
      expect(hook['timeout'], isA<int>());
      expect(hook['command'], contains('|| exit 2'));
    });
  });
}
