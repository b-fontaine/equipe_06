// Adaptateur PreToolUse pour Claude Code, appelé par le hook déclaré dans
// .claude/settings.local.json (non partagé) avant chaque appel d'outil visé.
//
// Il traduit l'appel de Claude Code vers le moteur de règles du dépôt
// (tool/garde_fou_agent.dart) et, pour `Bash`, vers les règles Git de
// tool/garde_fou_codex.dart (protection de `main`, push explicite).
//
// Contrat Claude Code : l'appel arrive en JSON sur l'entrée standard
// (`hook_event_name`, `cwd`, `tool_name`, `tool_input`). Le code de sortie 2
// bloque l'appel et renvoie le message écrit sur stderr à l'agent ; le code 0
// le laisse à la politique habituelle. Toute autre erreur ne bloque PAS : c'est
// pourquoi toute exception est ici convertie en refus (code 2).
//
// Aucun argument reçu n'est exécuté. Tests : test/tool/garde_fou_claude_test.dart.
import 'dart:convert';
import 'dart:io';

import 'garde_fou_agent.dart' as moteur;
import 'garde_fou_codex.dart' as codex;

const _illisible =
    'Garde-fou du dépôt : appel PreToolUse incomplet ou illisible.';

/// Outil Claude Code → (outil du moteur, argument du moteur, champ de Claude Code).
const _correspondance = <String, (String, String, String)>{
  'Read': ('view_file', 'AbsolutePath', 'file_path'),
  'Write': ('write_to_file', 'TargetFile', 'file_path'),
  'Edit': ('replace_file_content', 'TargetFile', 'file_path'),
  'MultiEdit': ('multi_replace_file_content', 'TargetFile', 'file_path'),
  'NotebookEdit': ('write_to_file', 'TargetFile', 'notebook_path'),
  'Grep': ('grep_search', 'SearchPath', 'path'),
  'Glob': ('grep_search', 'SearchPath', 'path'),
  'WebFetch': ('read_url_content', 'Url', 'url'),
};

/// Outils d'exécution de commandes : même adaptateur que Codex (`command`).
const _outilsShell = {'Bash', 'PowerShell'};

/// Outils que le matcher du hook doit couvrir (`Bash` et `PowerShell` inclus).
Iterable<String> get outilsSurveilles => [
  ..._outilsShell,
  ..._correspondance.keys,
];

/// Outils du moteur utilisés par la correspondance (vérifié par les tests).
Iterable<String> get outilsDuMoteurUtilises =>
    _correspondance.values.map((v) => v.$1).toSet();

Future<void> main() async {
  String? refus;
  try {
    final entree = await stdin.transform(utf8.decoder).join();
    refus = deciderClaude(entree, brancheCourante: _brancheGit);
  } catch (_) {
    refus = _illisible;
  }
  if (refus == null) return; // code 0 : l'appel suit la politique habituelle
  stderr.writeln(refus);
  await stderr.flush();
  exit(2);
}

/// Motif de refus pour un appel Claude Code reçu en JSON, ou `null` s'il passe.
String? deciderClaude(
  String entree, {
  required String? Function(String cwd) brancheCourante,
}) {
  try {
    final appel = jsonDecode(entree);
    if (appel is! Map || appel['hook_event_name'] != 'PreToolUse') {
      return _illisible;
    }
    final cwd = appel['cwd'];
    final outil = appel['tool_name'];
    final arguments = appel['tool_input'];
    if (cwd is! String || cwd.trim().isEmpty || outil is! String) {
      return _illisible;
    }

    if (_outilsShell.contains(outil)) {
      // Même format d'entrée que Codex : on réutilise son adaptateur tel quel.
      final decision = codex.deciderCodex(
        entree,
        brancheCourante: brancheCourante,
      );
      return decision['decision'] == 'block'
          ? (decision['reason'] ?? _illisible)
          : null;
    }

    final regle = _correspondance[outil];
    if (regle == null) return null; // outil non surveillé
    if (arguments is! Map) return _illisible;

    final (outilMoteur, cleMoteur, champ) = regle;
    final valeur = arguments[champ];
    // Grep et Glob sans chemin cherchent dans le dossier de travail : champ optionnel.
    final recherche = outil == 'Grep' || outil == 'Glob';
    if (valeur is! String && !(recherche && valeur == null)) {
      return _illisible;
    }
    final args = <String, Object?>{cleMoteur: valeur ?? ''};
    // Filtre de fichiers : `glob` pour Grep, `pattern` pour Glob.
    final filtre = arguments[outil == 'Glob' ? 'pattern' : 'glob'];
    if (recherche && filtre is String) args['Includes'] = [filtre];
    if (outil == 'Grep') {
      final large = _rechercheTropLarge(
        cwd: cwd,
        chemin: valeur as String?,
        filtre: filtre,
        type: arguments['type'],
      );
      if (large != null) return large;
    }
    final decision = moteur.decider(
      jsonEncode({
        'toolCall': {'name': outilMoteur, 'args': args},
        'workspacePaths': [cwd],
      }),
    );
    return decision['decision'] == 'allow'
        ? null
        : (decision['reason'] ?? _illisible);
  } catch (_) {
    return _illisible;
  }
}

/// Chemin en minuscules, séparateurs `/`, sans `./` ni `/` final.
String _normaliser(String chemin) {
  var c = chemin.trim().toLowerCase().replaceAll(r'\', '/');
  while (c.startsWith('./')) {
    c = c.substring(2);
  }
  while (c.length > 1 && c.endsWith('/')) {
    c = c.substring(0, c.length - 1);
  }
  return c == '.' ? '' : c;
}

/// Noms de fichiers d'environnement qu'un `glob` ne doit pas pouvoir atteindre.
const _nomsEnv = ['.env', '.env.local', '.env.production'];

/// Vrai si le `glob` peut désigner un fichier d'environnement. Un glob d'exclusion
/// (`!...`) ou illisible est traité comme dangereux : le contrôle de portée reste.
bool _globAtteintEnv(String glob) {
  final g = glob.trim().toLowerCase();
  if (g.startsWith('!')) return true;
  final motif = StringBuffer();
  // `**/` peut désigner zéro dossier : on le remplace par un marqueur.
  for (final c in g.replaceAll('**/', '\u0000').split('')) {
    motif.write(switch (c) {
      '\u0000' => '(?:.*/)?',
      '*' => '.*',
      '?' => '.',
      '{' => '(?:',
      '}' => ')',
      ',' => '|',
      _ => RegExp.escape(c),
    });
  }
  try {
    final re = RegExp('^(?:.*/)?$motif\$');
    return _nomsEnv.any(re.hasMatch);
  } catch (_) {
    return true;
  }
}

/// Un Grep qui couvre toute la racine du projet (ou au-dessus) sans filtre de
/// fichiers pourrait lire le contenu d'un .env. Il doit viser un sous-dossier
/// (lib/, test/, tool/, docs/…) ou se limiter par `glob` / `type`.
String? _rechercheTropLarge({
  required String cwd,
  required String? chemin,
  required Object? filtre,
  required Object? type,
}) {
  // Un `type` (dart, js…) se limite à des extensions. Un `glob` ne dispense du
  // contrôle que s'il n'atteint aucun fichier d'environnement.
  if ((filtre is String &&
          filtre.trim().isNotEmpty &&
          !_globAtteintEnv(filtre)) ||
      (type is String && type.trim().isNotEmpty)) {
    return null;
  }
  final racine = _normaliser(cwd);
  final cible = _normaliser(chemin ?? '');
  final couvreLaRacine =
      cible.isEmpty ||
      cible == '/' ||
      racine == cible ||
      racine.startsWith('$cible/');
  return couvreLaRacine
      ? 'Garde-fou du dépôt : recherche trop large (la racine du projet peut '
            'contenir un .env). Précise un sous-dossier (lib, test, tool, '
            'docs) dans `path`, ou limite la recherche avec `glob` ou `type`.'
      : null;
}

String? _brancheGit(String cwd) {
  final resultat = Process.runSync('git', [
    'symbolic-ref',
    '--quiet',
    '--short',
    'HEAD',
  ], workingDirectory: cwd);
  return resultat.exitCode == 0 ? (resultat.stdout as String).trim() : null;
}
