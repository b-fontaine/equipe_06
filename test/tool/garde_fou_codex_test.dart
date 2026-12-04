import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/garde_fou_agent.dart' as antigravity;
import '../../tool/garde_fou_codex.dart';

String appel(String outil, Object? commande) => jsonEncode({
  'hook_event_name': 'PreToolUse',
  'cwd': '/projet',
  'tool_name': outil,
  'tool_input': {'command': commande},
});

void main() {
  test('le lanceur Windows transmet le JSON du hook à Dart', () async {
    final config = jsonDecode(
      File('.codex/hooks.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final groupe = config['hooks']['PreToolUse'][0];
    final matcher = RegExp(groupe['matcher'] as String);
    expect(matcher.hasMatch('Bash'), isTrue);
    expect(matcher.hasMatch('apply_patch'), isTrue);
    final hook = groupe['hooks'][0];
    expect(hook['onFailure'], 'block');

    for (final commande in [
      'git status',
      'Get-Content -LiteralPath .env.local',
    ]) {
      final processus = await Process.start('powershell.exe', [
        '-NoProfile',
        '-NonInteractive',
        '-Command',
        hook['commandWindows'] as String,
      ]);
      final sortie = processus.stdout.transform(utf8.decoder).join();
      final erreur = processus.stderr.transform(utf8.decoder).join();
      final payload =
          jsonDecode(appel('Bash', commande)) as Map<String, dynamic>;
      payload['cwd'] = Directory.current.path;
      processus.stdin.writeln(jsonEncode(payload));
      await processus.stdin.close();
      expect(await processus.exitCode, 0, reason: await erreur);
      final resultat = jsonDecode(await sortie) as Map<String, dynamic>;
      if (commande == 'git status') {
        expect(resultat, isEmpty);
      } else {
        expect(resultat['decision'], 'block');
        expect(resultat['reason'], contains('.env'));
      }
    }
  }, skip: !Platform.isWindows);

  Map<String, String> decision(
    String entree, {
    String branche = 'feat/harnais-ci',
  }) => deciderCodex(entree, brancheCourante: (_) => branche);

  test('refuse les commandes dangereuses sans les lancer', () {
    for (final commande in [
      'Get-Content .env.local',
      'flutter pub upgrade',
      'dart pub upgrade',
      'rm -rf build',
      'Remove-Item -Recurse -Force build',
      'git push origin feature --force-with-lease',
      'git push origin +feature',
      'git reset --hard',
      'git clean -df',
      'git push origin HEAD:refs/heads/main',
      'git push origin',
      'git -C autre branch -D main',
      'git update-ref refs/heads/main HEAD',
      r'Remove-Item test\acceptance\temoin.feature',
      'git rm test/acceptance/temoin.feature',
      'Set-Content "test/acceptance/nom avec espaces.feature" x',
    ]) {
      expect(
        decision(appel('Bash', commande))['decision'],
        'block',
        reason: commande,
      );
    }
  });

  test('inspecte chaque chemin de patch, source et destination', () {
    for (final operation in [
      '*** Update File: test/acceptance/a.feature',
      '*** Delete File: test/acceptance/a.feature',
      '*** Add File: test/acceptance/a.feature',
      '*** Update File: lib/a.dart\n*** Move to: test/acceptance/a.feature',
      '*** Update File: test/acceptance/a.feature\n*** Move to: lib/a.dart',
      r'*** Delete File: C:\Projet\TEST\steps\..\acceptance\a.feature',
      '*** Add File: config/.env.local',
    ]) {
      expect(
        decision(
          appel('apply_patch', '*** Begin Patch\n$operation\n*** End Patch'),
        )['decision'],
        'block',
        reason: operation,
      );
    }
  });

  test(
    'autorise les opérations ordinaires et garde les règles Antigravity',
    () {
      for (final commande in [
        'git status',
        'flutter pub get',
        'git push origin feat/harnais-ci',
      ]) {
        expect(decision(appel('Bash', commande)), isEmpty);
      }
      expect(
        decision(
          appel(
            'apply_patch',
            '*** Begin Patch\n*** Add File: config/.env.example\n+FICTIF=1\n*** End Patch',
          ),
        ),
        isEmpty,
      );
      final appelAntigravity = jsonEncode({
        'toolCall': {
          'name': 'run_command',
          'args': {'CommandLine': 'flutter pub upgrade'},
        },
      });
      expect(antigravity.decider(appelAntigravity)['decision'], 'deny');
      expect(antigravity.decider('{}')['decision'], 'ask');
    },
  );

  test('protège main localement, tout en laissant inspecter Git', () {
    expect(decision(appel('Bash', 'git status'), branche: 'main'), isEmpty);
    expect(
      decision(
        appel('Bash', 'git commit -m exemple'),
        branche: 'main',
      )['decision'],
      'block',
    );
    expect(
      decision(
        appel(
          'apply_patch',
          '*** Begin Patch\n*** Delete File: lib/a.dart\n*** End Patch',
        ),
        branche: 'main',
      )['decision'],
      'block',
    );
  });

  test('un push avec option (--all, --mirror) n’est pas un push explicite', () {
    for (final commande in [
      'git push --all origin',
      'git push --mirror origin',
      'git push -u --all origin',
    ]) {
      expect(
        decision(appel('Bash', commande))['decision'],
        'block',
        reason: commande,
      );
    }
  });

  test('les commandes Git groupées ou imbriquées sont aussi contrôlées', () {
    for (final commande in [
      r'echo $(git push origin main)',
      '(git push origin main)',
      r'x=$(git reset --hard)',
      '(git checkout main)',
      '&{git push origin main}',
    ]) {
      expect(
        decision(appel('Bash', commande))['decision'],
        'block',
        reason: commande,
      );
    }
  });

  test('le mot « main » dans un message de commit n’est pas une cible', () {
    for (final commande in [
      'git commit -m "fix: main menu"',
      "git commit -m 'ajoute la main d\\'oeuvre'",
      'git commit -am "main courante"',
      'git tag -m "main d\'oeuvre" v1',
    ]) {
      expect(decision(appel('Bash', commande)), isEmpty, reason: commande);
    }
    // La protection de main reste entière pour les vraies cibles.
    for (final commande in [
      'git commit -m "ok" && git checkout main',
      'git commit -m "ok"; git push origin main',
      'git branch -m "main" autre',
    ]) {
      expect(
        decision(appel('Bash', commande))['decision'],
        'block',
        reason: commande,
      );
    }
  });

  test('PowerShell suit les mêmes règles que Bash', () {
    String texte(
      String outil,
      String commande, {
      String branche = 'feat/harnais-ci',
    }) => jsonEncode(decision(appel(outil, commande), branche: branche));
    for (final commande in [
      'Get-Content .env.local',
      'Set-Content test/acceptance/a.feature x',
      'Remove-Item -Recurse -Force build',
      'git push origin main',
    ]) {
      expect(
        decision(appel('PowerShell', commande))['decision'],
        'block',
        reason: commande,
      );
    }
    expect(decision(appel('PowerShell', 'git status')), isEmpty);
    expect(
      decision(appel('PowerShell', 'git status'), branche: 'main'),
      isEmpty,
    );
    expect(
      decision(
        appel('PowerShell', 'flutter test'),
        branche: 'main',
      )['decision'],
      'block',
    );
    expect(texte('Bash', 'git status'), '{}');
  });

  test('bloque les entrées invalides et les états Git indéterminés', () {
    for (final entree in [
      '',
      '{',
      '[]',
      '{}',
      appel('Bash', 42),
      appel('Bash', ' '),
      appel('apply_patch', 'patch illisible'),
      appel('apply_patch', '*** Begin Patch\n*** Delete File: \n*** End Patch'),
      appel('outil-inconnu', 'git status'),
    ]) {
      expect(decision(entree)['decision'], 'block', reason: entree);
    }
    expect(
      deciderCodex(
        appel('Bash', 'git status'),
        brancheCourante: (_) => null,
      )['decision'],
      'block',
    );
  });
}
