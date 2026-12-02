// Garde-fou de l'agent pour Antigravity, appelé par le hook PreToolUse de
// .agents/hooks.json avant chaque commande, lecture ou écriture de fichier.
//
// Il refuse la même liste que .claude/settings.json (Claude Code) : lire .env,
// écrire dans test/acceptance/, rm -rf, git push --force, flutter pub upgrade.
//
// Contrat (https://antigravity.google/docs/hooks/, lu le 29 novembre 2026) :
// l'appel d'outil arrive en JSON sur l'entrée standard (`toolCall.name`,
// `toolCall.args`, `workspacePaths`) ; le script écrit sa décision en JSON sur
// la sortie standard : `{"decision": "deny", "reason": "…"}` bloque l'appel,
// `{"decision": "allow"}` le laisse à la politique habituelle d'Antigravity
// (réglages du poste), `{"decision": "ask"}` le soumet à l'humain.
//
// Écrit en Dart, sans paquet externe : il tourne sous Windows, macOS et Linux
// sur tout poste où Flutter est installé. Tests : test/tool/garde_fou_agent_test.dart.
import 'dart:convert';
import 'dart:io';

Future<void> main() async {
  Map<String, String> decision;
  try {
    final entree = await stdin
        .transform(const Utf8Decoder(allowMalformed: true))
        .join();
    decision = decider(entree);
  } catch (_) {
    // Quoi qu'il arrive, Antigravity reçoit une décision lisible.
    decision = _illisible;
  }
  stdout.write(jsonEncode(decision));
  await stdout.flush();
}

/// Décision pour un appel d'outil reçu en JSON : `allow`, `deny` ou `ask`.
Map<String, String> decider(String entreeJson) {
  final Object? donnees;
  try {
    donnees = jsonDecode(entreeJson);
  } on FormatException {
    return _illisible;
  }
  if (donnees is! Map) return _illisible;
  final appel = donnees['toolCall'];
  if (appel is! Map || appel['name'] is! String) return _illisible;
  final outil = appel['name'] as String;
  final arguments = appel['args'] is Map ? appel['args'] as Map : const {};

  // L'argument que le script examine doit être un texte, sinon l'humain décide.
  final cle = _argumentExamine[outil];
  if (cle != null && arguments[cle] is! String) return _illisible;

  final racines = donnees['workspacePaths'] is List
      ? (donnees['workspacePaths'] as List).whereType<String>().toList()
      : const <String>[];

  final motif = _motifDeRefus(outil, arguments, racines);
  return motif == null
      ? {'decision': 'allow'}
      : {'decision': 'deny', 'reason': 'Garde-fou du dépôt : $motif'};
}

// Une entrée qu'on ne sait pas lire ne passe pas en silence : l'humain décide.
const _illisible = {
  'decision': 'ask',
  'reason':
      'Garde-fou du dépôt : appel d’outil illisible (tool/garde_fou_agent.dart), '
      'décision laissée à l’humain.',
};

/// Outils que le script contrôle : le matcher de .agents/hooks.json doit tous
/// les couvrir (vérifié par les tests).
Iterable<String> get outilsControles => _argumentExamine.keys;

/// Outils contrôlés (noms et arguments de la documentation d'Antigravity).
const _argumentExamine = {
  'run_command': 'CommandLine',
  'view_file': 'AbsolutePath',
  'grep_search': 'SearchPath',
  'read_url_content': 'Url',
  'write_to_file': 'TargetFile',
  'replace_file_content': 'TargetFile',
  'multi_replace_file_content': 'TargetFile',
};

String? _motifDeRefus(String outil, Map arguments, List<String> racines) {
  String texte(String cle) =>
      arguments[cle] is String ? arguments[cle] as String : '';

  switch (outil) {
    case 'run_command':
      return _motifCommande(texte('CommandLine'));
    case 'view_file':
      return _estFichierEnv(texte('AbsolutePath')) ? _motifEnv : null;
    case 'grep_search':
      final filtres = arguments['Includes'];
      final motifs = filtres is List
          ? filtres.whereType<String>()
          : [if (filtres is String) filtres];
      if (_estFichierEnv(texte('SearchPath')) || motifs.any(_citeEnv)) {
        return _motifEnv;
      }
      return null;
    case 'read_url_content':
      final url = texte('Url');
      return url.toLowerCase().startsWith('file:') && _estFichierEnv(url)
          ? _motifEnv
          : null;
    case 'write_to_file':
    case 'replace_file_content':
    case 'multi_replace_file_content':
      final cible = texte('TargetFile');
      if (_dansAcceptance(cible, racines)) return _motifAcceptance;
      if (_estFichierEnv(cible)) return _motifEnv;
      return null;
    default:
      return null;
  }
}

const _motifEnv =
    'les fichiers .env contiennent les secrets locaux et ne se lisent pas '
    '(le modèle sans secret est .env.example).';
const _motifAcceptance =
    'test/acceptance/ est modifié par des humains uniquement, dans une PR relue.';

// ---------------------------------------------------------------- chemins

/// Chemin en minuscules, sans guillemets, séparateurs `/`, `.` et `..` résolus.
String _normaliser(String chemin) {
  final segments = <String>[];
  final propre = chemin
      .replaceAll(RegExp('["\']'), '')
      .replaceAll(r'\', '/')
      .toLowerCase();
  for (final segment in propre.split('/')) {
    if (segment.isEmpty || segment == '.') continue;
    if (segment == '..') {
      if (segments.isNotEmpty) segments.removeLast();
      continue;
    }
    segments.add(segment);
  }
  return '/${segments.join('/')}';
}

bool _estFichierEnv(String chemin) {
  if (chemin.trim().isEmpty) return false;
  final nom = _normaliser(chemin.trim()).split('/').last;
  return nom == '.env' || (nom.startsWith('.env.') && nom != '.env.example');
}

/// Un motif de recherche (`*.env`, `.env*`…) qui vise un fichier .env.
bool _citeEnv(String motif) {
  final m = motif.toLowerCase();
  return m.contains('.env') && !m.endsWith('.env.example');
}

/// Le chemin est-il dans un dossier `test/acceptance/` du projet ? Le chemin est
/// d'abord rendu relatif au dossier de travail, pour qu'un projet rangé dans
/// `~/test/acceptance/…` ne soit pas bloqué tout entier.
bool _dansAcceptance(String chemin, [List<String> racines = const []]) {
  if (chemin.trim().isEmpty) return false;
  var relatif = _normaliser(chemin);
  for (final racine in racines.map(_normaliser)) {
    if (racine != '/' && relatif.startsWith('$racine/')) {
      relatif = relatif.substring(racine.length);
      break;
    }
  }
  return '$relatif/'.contains('/test/acceptance/');
}

// ---------------------------------------------------------------- commandes

String? _motifCommande(String ligne) {
  // Les guillemets ne protègent rien ici : `bash -c "rm -rf x"` se lit comme
  // `bash -c rm -rf x`, et `> "test/acceptance/a"` comme `> test/acceptance/a`.
  final minuscules = ligne.toLowerCase().replaceAll(RegExp('["\'`]'), ' ');

  // Comme la règle Bash(*.env*) de Claude Code : toute commande qui cite .env.
  if (minuscules.contains('.env')) {
    return 'commande qui cite un fichier .env : $_motifEnv';
  }

  // Redirections (> fichier, >> fichier, tee fichier) vers test/acceptance/.
  for (final cible in RegExp(
    r'(?:>>?|\btee\s+(?:-a\s+)?)\s*([^\s;&|<>()]+)',
  ).allMatches(minuscules).map((m) => m.group(1)!)) {
    if (_dansAcceptance(cible)) return _motifAcceptance;
  }

  // Chaque commande d'une chaîne (&&, ||, ;, |, &, retour à la ligne) est examinée.
  for (final morceau in minuscules.split(RegExp(r'&&|\|\||[;|&\n]'))) {
    final mots = _sansPrefixe(
      morceau
          .trim()
          .split(RegExp(r'\s+'))
          .map(_sansParentheses)
          .where((mot) => mot.isNotEmpty)
          .toList(),
    );
    if (mots.isEmpty) continue;
    final motif = _motifMots([_nomDeCommande(mots.first), ...mots.skip(1)]);
    if (motif != null) return motif;
  }
  return null;
}

/// `(rm` → `rm`, `\rm` → `rm`, `build)` → `build`.
String _sansParentheses(String mot) => mot
    .replaceFirst(RegExp(r'^[({\\!]+'), '')
    .replaceFirst(RegExp(r'[)}]+$'), '');

/// Nom d'une commande : `/bin/rm` → `rm`, `C:\Git\bin\git.exe` → `git`.
String _nomDeCommande(String mot) => mot
    .replaceAll(r'\', '/')
    .split('/')
    .last
    .replaceFirst(RegExp(r'\.(exe|bat|cmd)$'), '');

/// Retire ce qui précède la commande elle-même : `sudo`, `xargs`, `fvm`,
/// `VAR=valeur`, `then`… et `bash -c`, `cmd /c`, `powershell -Command`.
List<String> _sansPrefixe(List<String> mots) {
  const enveloppes = {
    'sudo', 'nohup', 'time', 'command', 'env', 'exec', 'xargs', 'fvm', //
    'if', 'then', 'else', 'elif', 'do', 'while', 'until', 'call', 'start',
  };
  const interpretes = {'bash', 'sh', 'zsh', 'cmd', 'powershell', 'pwsh'};
  var debut = 0;
  while (debut < mots.length) {
    final mot = _nomDeCommande(mots[debut]);
    if (enveloppes.contains(mot) ||
        RegExp(r'^[a-z_][a-z0-9_]*=').hasMatch(mots[debut])) {
      debut++;
    } else if (interpretes.contains(mot)) {
      // On saute l'interprète et ses options, jusqu'à la commande qu'il lance.
      debut++;
      while (debut < mots.length &&
          (mots[debut].startsWith('-') || mots[debut].startsWith('/'))) {
        debut++;
      }
    } else {
      break;
    }
  }
  return mots.sublist(debut);
}

String? _motifMots(List<String> mots) {
  final commande = mots.first;
  final options = mots.skip(1).where((mot) => mot.startsWith('-'));
  // Options courtes groupées à la manière Unix : -rf, -fr, -Rf, -r -f.
  bool courte(String lettre) => options.any(
    (o) => !o.startsWith('--') && o.substring(1).contains(lettre),
  );
  // Paramètres PowerShell, abrégeables : -Recurse (-r), -Force (-fo).
  bool powershell(String prefixe) => options.any((o) => o.startsWith(prefixe));
  // Options de cmd.exe, séparées ou collées : /s /q, /s/q, /q/s.
  final optionsCmd = mots.skip(1).where((m) => m.startsWith('/')).join();

  // rm -rf, sous toutes ses formes Unix.
  if (commande == 'rm' &&
      (courte('r') || options.contains('--recursive')) &&
      (courte('f') || options.contains('--force'))) {
    return 'suppression récursive forcée (rm -rf) refusée.';
  }
  // Équivalents Windows : Remove-Item -Recurse -Force, rmdir /s /q.
  const suppressionWindows = {
    'remove-item',
    'ri',
    'del',
    'erase',
    'rd',
    'rmdir',
  };
  if (suppressionWindows.contains(commande) &&
      ((powershell('-r') && powershell('-fo')) ||
          (optionsCmd.contains('/s') && optionsCmd.contains('/q')))) {
    return 'suppression récursive forcée (Remove-Item -Recurse -Force, '
        'rmdir /s /q) refusée.';
  }

  // git push --force, -f, --force-with-lease, ou +branche.
  if (commande == 'git') {
    final push = mots.indexOf('push');
    if (push > 0) {
      final suite = mots.skip(push + 1);
      final force = suite.any(
        (mot) =>
            mot.startsWith('--force') ||
            (mot.startsWith('-') &&
                !mot.startsWith('--') &&
                mot.contains('f')) ||
            mot.startsWith('+'),
      );
      if (force) {
        return 'git push forcé refusé : il réécrit l’historique partagé.';
      }
    }
  }

  // flutter pub upgrade, dart pub upgrade, flutter packages upgrade, même avec
  // des options entre les mots : les bibliothèques sont verrouillées.
  if (commande == 'flutter' || commande == 'dart') {
    for (var i = 1; i < mots.length - 1; i++) {
      if ((mots[i] == 'pub' || mots[i] == 'packages') &&
          mots[i + 1] == 'upgrade') {
        return '$commande ${mots[i]} upgrade refusé : les versions des '
            'bibliothèques sont verrouillées dans pubspec.lock (ajout de '
            'dépendance : voir le README).';
      }
    }
  }
  return null;
}
