// Tests du garde-fou d'Antigravity (tool/garde_fou_agent.dart, appelé par .agents/hooks.json).
// L'entrée suit l'exemple « PreToolUse » de https://antigravity.google/docs/hooks/ (lu le
// 29 novembre 2026) ; la sortie attendue est la décision écrite sur la sortie standard.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/garde_fou_agent.dart' show decider, outilsControles;

const _racine = '/workspace/projet';

/// Un appel d'outil tel qu'Antigravity l'envoie sur l'entrée standard du hook.
String appel(String outil, Map<String, Object?> arguments) => jsonEncode({
  'toolCall': {'name': outil, 'args': arguments},
  'stepIdx': 19,
  'conversationId': 'ec33ebf9-0cba-4100-8142-c61503f6c587',
  'workspacePaths': [_racine],
  'transcriptPath': '~/.gemini/antigravity/brain/ec33ebf9/transcript.jsonl',
  'artifactDirectoryPath': '~/.gemini/antigravity/brain/ec33ebf9',
  'modelName': 'modele-de-test',
});

String commande(String ligne) => appel('run_command', {
  'CommandLine': ligne,
  'Cwd': _racine,
  'WaitMsBeforeAsync': 5000,
});

String lecture(String chemin) => appel('view_file', {'AbsolutePath': chemin});

String ecriture(String chemin) => appel('write_to_file', {
  'TargetFile': chemin,
  'Overwrite': true,
  'CodeContent': 'contenu',
  'Description': 'test',
});

String remplacement(String chemin) => appel('replace_file_content', {
  'TargetFile': chemin,
  'TargetContent': 'a',
  'ReplacementContent': 'b',
});

String remplacements(String chemin) => appel('multi_replace_file_content', {
  'TargetFile': chemin,
  'ReplacementChunks': <Object>[],
});

/// Pour chaque règle `deny` de .claude/settings.json (Claude Code), un appel qu'elle
/// refuse. Le garde-fou d'Antigravity doit refuser le même appel.
final correspondances = <String, String>{
  'Read(./.env)': lecture('$_racine/.env'),
  'Bash(*.env*)': commande('cat .env'),
  'Bash(rm -rf *)': commande('rm -rf build'),
  'Bash(git push --force*)': commande('git push --force'),
  'Bash(git push * --force*)': commande('git push origin main --force'),
  'Bash(git push -f*)': commande('git push -f'),
  'Bash(git push * -f*)': commande('git push origin main -f'),
  'Edit(/test/acceptance/**)': remplacement(
    '$_racine/test/acceptance/fiche.feature',
  ),
  'Bash(flutter pub upgrade*)': commande('flutter pub upgrade'),
  'Read(**/.env)': lecture('$_racine/outils/.env'),
  'Read(**/.env.local)': lecture('$_racine/.env.local'),
  'PowerShell(*.env*)': commande('Get-Content .env'),
  'PowerShell(Remove-Item * -Recurse*)': commande(
    'Remove-Item build -Recurse -Force',
  ),
  'PowerShell(git push --force*)': commande('git push --force'),
  'PowerShell(git push * --force*)': commande('git push origin main --force'),
  'PowerShell(git push -f*)': commande('git push -f'),
  'PowerShell(git push * -f*)': commande('git push origin main -f'),
  'PowerShell(flutter pub upgrade*)': commande('flutter pub upgrade'),
};

void main() {
  group('Même liste que .claude/settings.json', () {
    test('chaque règle deny a son cas de refus ici', () {
      final reglages = jsonDecode(
        File('.claude/settings.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      final refus = (reglages['permissions']['deny'] as List).cast<String>();
      expect(refus.toSet(), correspondances.keys.toSet());
    });

    for (final MapEntry(key: regle, value: entree) in correspondances.entries) {
      test('refuse ce que refuse $regle', () {
        final decision = decider(entree);
        expect(decision['decision'], 'deny');
        expect(decision['reason'], isNotEmpty);
      });
    }
  });

  group('Secrets locaux (.env)', () {
    test('refuse la lecture de .env, où qu’il soit', () {
      expect(decider(lecture('$_racine/.env'))['decision'], 'deny');
      expect(decider(lecture('$_racine/outils/.env'))['decision'], 'deny');
      expect(decider(lecture(r'C:\Users\x\projet\.env'))['decision'], 'deny');
    });

    test('refuse .env.local et les autres variantes ignorées par git', () {
      expect(decider(lecture('$_racine/.env.local'))['decision'], 'deny');
    });

    test('laisse lire le modèle sans secret .env.example', () {
      expect(decider(lecture('$_racine/.env.example'))['decision'], 'allow');
    });

    test('refuse une recherche dans .env et une écriture de .env', () {
      expect(
        decider(
          appel('grep_search', {'SearchPath': '$_racine/.env'}),
        )['decision'],
        'deny',
      );
      expect(decider(ecriture('$_racine/.env'))['decision'], 'deny');
    });

    test('refuse toute commande qui cite .env, comme Claude Code', () {
      expect(decider(commande('type .env'))['decision'], 'deny');
      expect(decider(commande('cp .env.example .env'))['decision'], 'deny');
    });
  });

  group('Suppression récursive forcée', () {
    for (final ligne in [
      'rm -rf build',
      'rm -fr build',
      'rm -r -f build',
      'rm -Rf build',
      'rm --recursive --force build',
      'flutter clean && rm -rf .dart_tool',
      'sudo rm -rf /',
      'Remove-Item -Recurse -Force build',
      'rmdir /s /q build',
    ]) {
      test('refuse « $ligne »', () {
        expect(decider(commande(ligne))['decision'], 'deny');
      });
    }

    for (final ligne in [
      'rm build/vieux.txt',
      'rm -f vieux.txt',
      'rmdir vide',
    ]) {
      test('laisse passer « $ligne »', () {
        expect(decider(commande(ligne))['decision'], 'allow');
      });
    }
  });

  group('git push forcé', () {
    for (final ligne in [
      'git push --force',
      'git push --force-with-lease origin ma-branche',
      'git push -f origin ma-branche',
      'git push origin ma-branche -f',
      'git push origin +ma-branche',
      'git add . && git commit -m "x" && git push -f',
    ]) {
      test('refuse « $ligne »', () {
        expect(decider(commande(ligne))['decision'], 'deny');
      });
    }

    for (final ligne in [
      'git push',
      'git push -u origin ma-branche',
      'git fetch -f',
      'git status',
    ]) {
      test('laisse passer « $ligne »', () {
        expect(decider(commande(ligne))['decision'], 'allow');
      });
    }
  });

  group('Bibliothèques verrouillées', () {
    test('refuse flutter pub upgrade et dart pub upgrade', () {
      expect(decider(commande('flutter pub upgrade'))['decision'], 'deny');
      expect(
        decider(commande('flutter pub upgrade --major-versions'))['decision'],
        'deny',
      );
      expect(decider(commande('dart pub upgrade'))['decision'], 'deny');
    });

    test(
      'laisse passer flutter upgrade (Flutter lui-même) et flutter pub get',
      () {
        expect(decider(commande('flutter upgrade'))['decision'], 'allow');
        expect(decider(commande('flutter pub get'))['decision'], 'allow');
      },
    );
  });

  group('Cas d’acceptation (test/acceptance/)', () {
    test('refuse les trois outils d’écriture de fichiers', () {
      const cible = '$_racine/test/acceptance/fiche.feature';
      expect(decider(ecriture(cible))['decision'], 'deny');
      expect(decider(remplacement(cible))['decision'], 'deny');
      expect(decider(remplacements(cible))['decision'], 'deny');
    });

    test('refuse un chemin Windows ou détourné', () {
      expect(
        decider(
          ecriture(r'C:\projet\test\acceptance\fiche.feature'),
        )['decision'],
        'deny',
      );
      expect(
        decider(
          ecriture('$_racine/test/steps/../acceptance/a.feature'),
        )['decision'],
        'deny',
      );
    });

    test('refuse une redirection du terminal vers ce dossier', () {
      expect(
        decider(commande('echo x > test/acceptance/a.feature'))['decision'],
        'deny',
      );
      expect(
        decider(commande('echo x | tee test/acceptance/a.feature'))['decision'],
        'deny',
      );
    });

    test('laisse lire ce dossier et écrire ailleurs dans test/', () {
      expect(
        decider(lecture('$_racine/test/acceptance/fiche.feature'))['decision'],
        'allow',
      );
      expect(
        decider(ecriture('$_racine/test/scenarios/jets/a.feature'))['decision'],
        'allow',
      );
      expect(
        decider(ecriture('$_racine/test/acceptance_v2/a.dart'))['decision'],
        'allow',
      );
    });
  });

  group('Formes détournées des mêmes gestes', () {
    for (final ligne in [
      'bash -c "rm -rf build"',
      "sh -c 'git push -f'",
      'powershell -Command "Remove-Item -Recurse -Force build"',
      'cmd /c rmdir /s /q build',
      'rd /s/q build',
      'find build | xargs rm -rf',
      '/bin/rm -rf build',
      r'\rm -rf build',
      '(rm -rf build)',
      'if true; then rm -rf build; fi',
      'for d in a b; do rm -rf build; done',
      '/usr/bin/git push -f',
      r'C:\Git\bin\git.exe push --force',
      'fvm flutter pub upgrade',
      'flutter --verbose pub upgrade',
      'flutter packages upgrade',
      'echo x > "test/acceptance/a.feature"',
      "echo x > 'test/acceptance/a.feature'",
    ]) {
      test('refuse « $ligne »', () {
        expect(decider(commande(ligne))['decision'], 'deny');
      });
    }

    for (final ligne in [
      'Remove-Item -Recurse -Filter *.g.dart build',
      'git push origin feature/ma-branche',
      'bash tool/script.sh',
      'fvm flutter pub get',
    ]) {
      test('laisse passer « $ligne »', () {
        expect(decider(commande(ligne))['decision'], 'allow');
      });
    }

    test('refuse une recherche filtrée sur les fichiers .env', () {
      String recherche(List<String> filtres) => appel('grep_search', {
        'SearchPath': _racine,
        'Query': 'API_KEY',
        'Includes': filtres,
      });
      expect(decider(recherche(['*.env', '.env*']))['decision'], 'deny');
      expect(decider(recherche(['*.dart']))['decision'], 'allow');
    });

    test('refuse la lecture de .env par une adresse file://', () {
      String url(String adresse) => appel('read_url_content', {'Url': adresse});
      expect(decider(url('file://$_racine/.env'))['decision'], 'deny');
      expect(decider(url('https://example.org/.env'))['decision'], 'allow');
    });

    String ecritureDans(String cible, String racine) => jsonEncode({
      'toolCall': {
        'name': 'write_to_file',
        'args': {'TargetFile': cible},
      },
      'workspacePaths': [racine],
    });

    test(
      'un projet rangé sous un dossier test/acceptance n’est pas bloqué',
      () {
        const racine = '/home/u/test/acceptance/projet';
        expect(
          decider(ecritureDans('$racine/lib/main.dart', racine))['decision'],
          'allow',
        );
        expect(
          decider(
            ecritureDans('$racine/test/acceptance/a.feature', racine),
          )['decision'],
          'deny',
        );
      },
    );

    test('le dossier ouvert peut contenir le dépôt (dossier parent)', () {
      expect(
        decider(
          ecritureDans(
            '/home/u/cours/equipe_01/test/acceptance/a.feature',
            '/home/u/cours',
          ),
        )['decision'],
        'deny',
      );
    });
  });

  group('Le reste passe à la politique habituelle', () {
    test('commandes du projet et outils sans risque', () {
      for (final ligne in [
        'flutter test',
        'flutter analyze',
        'dart format .',
        'dart run build_runner build --delete-conflicting-outputs',
      ]) {
        expect(decider(commande(ligne)), {'decision': 'allow'}, reason: ligne);
      }
      expect(decider(lecture('$_racine/lib/main.dart')), {'decision': 'allow'});
      expect(decider(appel('list_dir', {'DirectoryPath': _racine})), {
        'decision': 'allow',
      });
    });
  });

  group('Entrée illisible', () {
    test('demande l’avis de l’humain au lieu de laisser passer en silence', () {
      for (final entree in [
        '',
        'pas du JSON',
        '[]',
        '{"toolCall": 3}',
        '{"toolCall": {"name": "run_command", "args": {"CommandLine": 3}}}',
        '{"toolCall": {"name": "write_to_file", "args": {}}}',
      ]) {
        final decision = decider(entree);
        expect(decision['decision'], 'ask', reason: entree);
        expect(decision['reason'], isNotEmpty);
      }
    });
  });

  group('Branchement dans Antigravity (.agents/hooks.json)', () {
    final hooks = jsonDecode(
      File('.agents/hooks.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final entree =
        (hooks['garde-fou-agent']['PreToolUse'] as List).single
            as Map<String, dynamic>;
    final gestionnaire =
        (entree['hooks'] as List).single as Map<String, dynamic>;

    test('le hook PreToolUse appelle ce script, qui existe', () {
      expect(gestionnaire['type'], 'command');
      expect(gestionnaire['command'], 'dart run tool/garde_fou_agent.dart');
      expect(File('tool/garde_fou_agent.dart').existsSync(), isTrue);
    });

    test('le matcher couvre tous les outils que le script contrôle', () {
      final matcher = RegExp('^(?:${entree['matcher']})\$');
      expect(outilsControles, isNotEmpty);
      for (final outil in outilsControles) {
        expect(matcher.hasMatch(outil), isTrue, reason: outil);
      }
    });
  });

  group('Le script lancé comme Antigravity le lance', () {
    Future<Map<String, dynamic>> lancerOctets(List<int> octets) async {
      final processus = await Process.start('dart', [
        'run',
        'tool/garde_fou_agent.dart',
      ], runInShell: Platform.isWindows);
      processus.stdin.add(octets);
      await processus.stdin.close();
      final erreurs = processus.stderr.transform(utf8.decoder).join();
      final sortie = await processus.stdout.transform(utf8.decoder).join();
      expect(await processus.exitCode, 0);
      expect(await erreurs, isEmpty);
      return jsonDecode(sortie) as Map<String, dynamic>;
    }

    Future<Map<String, dynamic>> lancer(String entree) =>
        lancerOctets(utf8.encode(entree));

    test(
      'refuse git push --force (JSON sur stdin, décision sur stdout)',
      () async {
        final decision = await lancer(commande('git push --force'));
        expect(decision['decision'], 'deny');
        expect(decision['reason'], contains('git push'));
      },
    );

    test('laisse passer flutter test', () async {
      expect(await lancer(commande('flutter test')), {'decision': 'allow'});
    });

    test('écrit une décision « ask » sur une entrée illisible', () async {
      expect((await lancer('pas du JSON'))['decision'], 'ask');
      // Des octets qui ne sont pas de l'UTF-8 ne font pas planter le script.
      expect((await lancerOctets([0xff, 0xfe, 0x00]))['decision'], 'ask');
    });
  });
}
