// Hook PostToolUse de Claude Code : lance `flutter test` après chaque
// modification de code (exigence du thème B : « hook PostToolUse qui lance
// flutter test »), déclaré dans .claude/settings.json.
//
// Le hook arrive APRÈS l'outil : il ne peut rien bloquer. En cas d'échec, le
// code de sortie 2 renvoie la fin de la sortie de `flutter test` à l'agent, qui
// voit tout de suite ce qu'il vient de casser. Succès : silence, code 0.
//
// Il ne remplace aucun test : c'est toujours la suite complète. Il ne se
// déclenche que lorsqu'un fichier qui peut changer le résultat est modifié
// (code Dart de lib/, test/ et tool/, scénarios .feature, pubspec.yaml) ; une
// retouche de README, de JOURNAL.md ou de documentation ne lance rien. Un
// appel illisible lance la suite : dans le doute, on vérifie.
//
// Racine du projet : la variable CLAUDE_PROJECT_DIR, sinon le `cwd` de l'appel,
// sinon le dossier courant. Un chemin sous cette racine est jugé depuis la racine
// (docs/exemples/lib/demo.dart ne déclenche rien) ; hors de la racine, on ne sait
// pas, donc on vérifie.
//
// Limites : seules les modifications faites par les outils Edit, Write et
// MultiEdit sont vues ; un fichier changé par une commande shell ne l'est pas.
// Le délai externe de 300 s (.claude/settings.json) est celui de Claude Code :
// au-delà, il abandonne le hook et perd sa sortie ; la suite doit donc rester
// sous cinq minutes. La CI reste le contrôle qui fait foi. Tests : test/tool/hook_post_edition_test.dart.
import 'dart:convert';
import 'dart:io';

/// Outils de modification de fichier visés (le matcher du hook les reprend).
const _outilsDeModification = {'Edit', 'Write', 'MultiEdit'};

/// Fichiers dont la modification peut changer le résultat de `flutter test`.
final _fichiersAVerifier = RegExp(
  r'(^|/)(lib|test|tool)/.+\.dart$|(^|/)test/.+\.feature$|(^|/)pubspec\.yaml$',
  // Windows ne distingue pas les majuscules des minuscules dans un chemin.
  caseSensitive: false,
);

/// Même filtre, depuis la racine du projet (chemin relatif à cette racine).
final _fichiersAVerifierDepuisLaRacine = RegExp(
  r'^(lib|test|tool)/.+\.dart$|^test/.+\.feature$|^pubspec\.yaml$',
  caseSensitive: false,
);

/// Nombre de lignes de la fin de la sortie renvoyées à l'agent.
const _lignesRenvoyees = 60;

Future<void> main() async {
  final entree = await stdin
      .transform(const Utf8Decoder(allowMalformed: true))
      .join();
  final racine = racineDuProjet(entree, Platform.environment);
  if (!doitLancerLesTests(entree, racine: racine)) return;

  final ProcessResult resultat;
  try {
    resultat = await Process.run(
      'flutter',
      ['test', '--reporter', 'expanded'],
      workingDirectory: racine,
      runInShell: Platform.isWindows,
    );
  } on ProcessException catch (e) {
    // flutter introuvable ou dossier absent : on le dit à l'agent, on ne se tait pas.
    stderr.writeln('Impossible de lancer flutter test : ${e.message}');
    await stderr.flush();
    exit(2);
  }
  if (resultat.exitCode == 0) return;

  stderr.writeln(
    'flutter test a échoué après la modification (code ${resultat.exitCode}) :',
  );
  stderr.writeln(resumeDeLechec('${resultat.stdout}\n${resultat.stderr}'));
  await stderr.flush();
  exit(2);
}

/// Vrai s'il faut lancer la suite : fichier de code modifié, ou appel illisible.
/// Avec [racine], un chemin sous la racine (ou relatif) est jugé depuis elle.
bool doitLancerLesTests(String entree, {String? racine}) {
  try {
    final appel = jsonDecode(entree);
    if (appel is! Map || appel['hook_event_name'] != 'PostToolUse') return true;
    final outil = appel['tool_name'];
    if (outil is String && !_outilsDeModification.contains(outil)) return false;
    final arguments = appel['tool_input'];
    final chemin = arguments is Map ? arguments['file_path'] : null;
    if (chemin is! String || chemin.trim().isEmpty) return true;
    final normalise = chemin.trim().replaceAll(r'\', '/');
    if (racine != null) {
      final relatif = _relatifALaRacine(normalise, racine);
      if (relatif != null) {
        return _fichiersAVerifierDepuisLaRacine.hasMatch(relatif);
      }
    }
    return _fichiersAVerifier.hasMatch(normalise);
  } catch (_) {
    return true;
  }
}

/// La fin de la sortie (là où `flutter test` écrit son bilan), bornée.
String resumeDeLechec(String sortie) {
  final lignes = sortie.trimRight().split('\n');
  final fin = lignes.length > _lignesRenvoyees
      ? lignes.sublist(lignes.length - _lignesRenvoyees)
      : lignes;
  return fin.join('\n');
}

/// Chemin relatif à [racine] (sans tenir compte de la casse, comme Windows), ou
/// null pour un chemin absolu hors de la racine.
String? _relatifALaRacine(String chemin, String racine) {
  if (!chemin.startsWith('/') && !RegExp(r'^[A-Za-z]:/').hasMatch(chemin)) {
    return chemin; // déjà relatif au projet
  }
  var base = racine.trim().replaceAll(r'\', '/');
  while (base.endsWith('/')) {
    base = base.substring(0, base.length - 1);
  }
  final debut = '$base/'.toLowerCase();
  return chemin.toLowerCase().startsWith(debut)
      ? chemin.substring(debut.length)
      : null;
}

/// Racine du projet : CLAUDE_PROJECT_DIR, sinon le `cwd` de l'appel, sinon rien
/// (le dossier courant sert alors).
String? racineDuProjet(String entree, Map<String, String> variables) {
  final dossier = variables['CLAUDE_PROJECT_DIR']?.trim();
  if (dossier != null && dossier.isNotEmpty) return dossier;
  try {
    final appel = jsonDecode(entree);
    final cwd = appel is Map ? appel['cwd'] : null;
    return cwd is String && cwd.trim().isNotEmpty ? cwd.trim() : null;
  } catch (_) {
    return null;
  }
}
