// Adaptateur PreToolUse pour la CLI Codex. Aucun argument reçu n'est exécuté.
import 'dart:convert';
import 'dart:io';

import 'garde_fou_agent.dart' as antigravity;

const _illisible = 'appel PreToolUse incomplet ou illisible.';
const _main = 'modification directe de main refusée.';

Future<void> main() async {
  Map<String, String> decision;
  try {
    final entree = await stdin.transform(utf8.decoder).join();
    decision = deciderCodex(entree, brancheCourante: _brancheGit);
  } on Exception {
    decision = _bloquer(_illisible);
  }
  stdout.writeln(jsonEncode(decision));
  await stdout.flush();
}

Map<String, String> deciderCodex(
  String entree, {
  required String? Function(String cwd) brancheCourante,
}) {
  try {
    final appel = jsonDecode(entree);
    if (appel is! Map || appel['hook_event_name'] != 'PreToolUse') {
      return _bloquer(_illisible);
    }
    final cwd = appel['cwd'];
    final outil = appel['tool_name'];
    final arguments = appel['tool_input'];
    final commande = arguments is Map ? arguments['command'] : null;
    if (cwd is! String ||
        cwd.trim().isEmpty ||
        commande is! String ||
        commande.trim().isEmpty) {
      return _bloquer(_illisible);
    }

    final motif = switch (outil) {
      'Bash' || 'PowerShell' => _verifierCommande(commande, cwd),
      'apply_patch' => _verifierPatch(commande, cwd),
      _ => _illisible,
    };
    if (motif != null) return _bloquer(motif);

    final branche = brancheCourante(cwd);
    if (branche == null || branche.isEmpty) {
      return _bloquer('branche du dépôt indéterminée.');
    }
    if (branche == 'main' &&
        !((outil == 'Bash' || outil == 'PowerShell') &&
            _inspectionGit.hasMatch(commande.trim()))) {
      return _bloquer(_main);
    }
    return {};
  } on Exception {
    return _bloquer(_illisible);
  }
}

Map<String, String> _bloquer(String raison) => {
  'decision': 'block',
  'reason': 'Garde-fou du dépôt : $raison',
};

/// Branche courante du dépôt de `cwd`, ou `null` si elle est indéterminée.
String? _brancheGit(String cwd) {
  final resultat = Process.runSync('git', [
    'symbolic-ref',
    '--quiet',
    '--short',
    'HEAD',
  ], workingDirectory: cwd);
  return resultat.exitCode == 0 ? (resultat.stdout as String).trim() : null;
}

String? _refusExistant(String outil, String cle, String valeur, String cwd) {
  final decision = antigravity.decider(
    jsonEncode({
      'toolCall': {
        'name': outil,
        'args': {cle: valeur},
      },
      'workspacePaths': [cwd],
    }),
  );
  return switch (decision['decision']) {
    'allow' => null,
    _ =>
      decision['reason']?.replaceFirst('Garde-fou du dépôt : ', '') ??
          _illisible,
  };
}

String? _cheminProtege(String chemin, String cwd) =>
    _refusExistant('write_to_file', 'TargetFile', chemin, cwd);

final _entetePatch = RegExp(
  r'^\*\*\* (Add File|Update File|Delete File|Move to): (.+)$',
);

String? _verifierPatch(String patch, String cwd) {
  final lignes = const LineSplitter().convert(patch.trimRight());
  if (lignes.length < 3 ||
      lignes.first != '*** Begin Patch' ||
      lignes.last != '*** End Patch') {
    return _illisible;
  }
  String? operation;
  var peutDeplacer = false;
  for (final ligne in lignes.skip(1).take(lignes.length - 2)) {
    final entete = _entetePatch.firstMatch(ligne);
    if (entete != null) {
      final type = entete.group(1)!;
      final chemin = entete.group(2)!.trim();
      if (chemin.isEmpty || (type == 'Move to' && !peutDeplacer)) {
        return _illisible;
      }
      if (type != 'Move to') operation = type;
      peutDeplacer = type == 'Update File';
      final motif = _cheminProtege(chemin, cwd);
      if (motif != null) return motif;
      continue;
    }
    peutDeplacer = false;
    final contenuValide = switch (operation) {
      'Add File' => ligne.startsWith('+'),
      'Update File' =>
        ligne == '*** End of File' ||
            ligne.isEmpty ||
            ligne.startsWith('@@') ||
            const [' ', '+', '-'].any(ligne.startsWith),
      _ => false,
    };
    if (!contenuValide) return _illisible;
  }
  return operation == null ? _illisible : null;
}

final _argumentsShell = RegExp(r'''"[^"]*"|'[^']*'|[^\s"';&|<>()]+''');
final _inspectionGit = RegExp(
  r'^git[ \t]+(?:status|diff|log|show|branch --show-current)$',
  caseSensitive: false,
);
final _git = RegExp(r'(?:^|[\s/\\])git(?:\.exe|\.cmd|\.bat)?\s+(.+)$');
final _mentionMain = RegExp(r'(^|[\s:/+=])main(?=$|[\s~^])');
final _operationGit = RegExp(
  r'(?:^|\s)(?:branch|checkout|switch|update-ref|reset|merge|rebase|commit|pull|fetch|restore|worktree|symbolic-ref|tag)(?=\s|$)',
);
final _destructionGit = RegExp(
  r'(?:^|\s)(?:reset\s+.*--hard\b|clean\s+(?:.*\s)?(?:--force\b|-[a-z]*f[a-z]*(?=\s|$)))',
);
final _push = RegExp(r'(?:^|\s)push(?=\s|$)');
final _pushExplicite = RegExp(
  // Le dépôt distant et la branche commencent par une lettre ou un chiffre :
  // `--all` ou `--mirror` ne peuvent pas passer pour un dépôt distant.
  r'^push(?:\s+(?:-u|--set-upstream))?\s+\w[\w.-]*\s+(?:refs/heads/)?\w[\w./-]*$',
);

/// Message d'un commit ou d'un tag (`-m "..."`, `-am '...'`, `--message=...`) :
/// du texte libre, qui ne désigne aucune branche. Il est masqué avant l'analyse.
final _messageCommit = RegExp(
  r'''\b(commit|tag)\b([^;&|]*?\s(?:-[a-z]*m|--message)(?:=|\s+))(?:"[^"]*"|'[^']*')''',
);

String? _verifierCommande(String commande, String cwd) {
  final motif = _refusExistant('run_command', 'CommandLine', commande, cwd);
  if (motif != null) return motif;

  // Le moteur Antigravity reconnaît déjà les redirections. Codex protège
  // également les chemins explicites donnés en argument à un programme.
  for (final argument in _argumentsShell.allMatches(commande)) {
    final motif = _cheminProtege(argument.group(0)!, cwd);
    if (motif != null) return motif;
  }

  // `$(git ...)`, `(git ...)` et `&{git ...}` sont analysés comme `git ...`.
  final normalisee = commande
      .toLowerCase()
      .replaceAllMapped(_messageCommit, (m) => '${m[1]}${m[2]}msg')
      .replaceAll(RegExp('["\'\x60]'), '')
      .replaceAll(RegExp(r'[(){}]'), ' ');
  for (final segment in normalisee.split(RegExp(r'[;&|\r\n]'))) {
    final arguments = _git.firstMatch(segment.trim())?.group(1);
    if (arguments == null) continue;
    if (_destructionGit.hasMatch(arguments)) {
      return 'commande Git destructive refusée.';
    }
    final push = _push.firstMatch(arguments);
    if (push != null) {
      final envoi = arguments.substring(push.start).trim();
      if (_mentionMain.hasMatch(envoi) ||
          !_pushExplicite.hasMatch(envoi) ||
          envoi.endsWith(' head')) {
        return 'push refusé : indiquer explicitement une branche autre que main.';
      }
    }
    if (_operationGit.hasMatch(arguments) && _mentionMain.hasMatch(arguments)) {
      return _main;
    }
  }
  return null;
}
