# TRS de la ligne 4 (projet fil rouge, équipe 06, Flutter)

Tableau de bord du TRS de la ligne 4 : c'est l'affichage du projet (`lib/features/trs/`), calculé sur une campagne fictive de 6 postes × 90 quarts enregistrée dans le navigateur ; on y saisit les arrêts et les pièces, et on y importe un CSV (exemple : `docs/exemples/declarations_nuit_24_octobre.csv`). Voir « Utiliser l'application » plus bas. Il est construit sur le squelette Flutter du cours : Clean Architecture, `get_it`, `flutter_bloc`, base SQLite `drift`, tests TDD et BDD.

La fonctionnalité `jets` (lancer un dé) est l'exemple générique du squelette, commun à toutes les équipes. Elle ne fait pas partie de l'affichage final : on la garde de côté, comme modèle de rangement du code. Pour l'ouvrir : `flutter run -d chrome --dart-define=EXEMPLE_JETS=true`.

> **Données fictives uniquement, aucun secret.** Le dépôt est public, et tout ce qui est dans le build web l'est aussi : pas de clé d'API, pas de mot de passe, pas de donnée personnelle réelle, ni dans le code, ni dans les tests, ni dans un prompt.

## Utiliser l'application

Site publié : https://b-fontaine.github.io/equipe_06/

Le rôle se choisit en haut de l'écran. Il est simulé : ni compte, ni mot de passe.

| Action | Responsable | Opérateur |
|---|---|---|
| Voir le TRS, le Pareto des arrêts et la disponibilité d'un quart | Toute la ligne | Son poste |
| Ajouter un arrêt ou des pièces | Oui | Sur son poste |
| Corriger ou supprimer, créer un quart ou un OF, importer un CSV | Oui | Non |
| Gérer les postes, les OF, les quarts et les déclarations (écran « Gestion des données ») | Oui | Non |
| Exporter les TRS en CSV | Oui | Non |
| Réinitialiser les données | Oui | Non |
| Consulter la base d'essai (bouton « Base de données ») | Oui | Non |

**Réinitialiser les données.** Les saisies restent dans le navigateur, même après une mise à jour du site. Le bouton « Réinitialiser les données » les efface définitivement, après confirmation, et recharge la campagne fictive de départ. À faire avant chaque démonstration, et après une mise à jour qui change le jeu de démonstration.

## Version de Flutter

**Flutter 3.50 ou plus récent ; testé avec 3.50.1 (Dart 3.14.0), la version de la CI, qui fait foi.** Vérifiez la vôtre avec `flutter --version`. Les outils de génération de code du projet (`build_runner` 2.17.1, nécessaire à `bdd_widget_test` 3.1.0) ne fonctionnent pas avant Flutter 3.50.

Deux commandes à ne pas confondre : `flutter upgrade` met à jour **Flutter** lui-même (permis, pour un poste plus ancien que 3.50) ; `flutter pub upgrade` changerait les **bibliothèques verrouillées** du projet (interdit, et refusé à l'agent : par `.claude/settings.json` avec Claude Code, par `.agents/hooks.json` avec Antigravity). Les versions exactes des bibliothèques sont verrouillées dans `pubspec.lock`, qui est versionné. La CI installe les dépendances avec `flutter pub get --enforce-lockfile` : elle échoue si `pubspec.lock` ne correspond pas à `pubspec.yaml`, ou s'il faudrait le modifier.

Ajouter une dépendance se fait par une PR dédiée, avec l'accord de l'équipe et de l'enseignant :

1. `flutter pub add <paquet>` ;
2. vérifier que les commandes de « Vérifier avant une PR » restent vertes ;
3. commiter `pubspec.yaml` et `pubspec.lock` ensemble, dans cette PR.

**Import des widgets.** Depuis Flutter 3.50, `package:flutter/material.dart` est déprécié : ce projet importe `package:material_ui/material_ui.dart`, et `flutter analyze` signale l'ancien import. Les supports de la séance 1 montrent encore l'ancien import : remplacez-le quand vous reprenez un exemple.

## Démarrer : les commandes après le clone

Après `gh repo clone …` et `cd` dans le dossier du dépôt, tapez dans cet ordre :

| Commande | Ce qu'elle fait | Ce que vous devez voir |
|---|---|---|
| `flutter pub get` | Télécharge les bibliothèques, aux versions de `pubspec.lock` | `Got dependencies!` |
| `dart run build_runner build --force-jit` | Génère le code de la base et les tests des scénarios `.feature` | `Built with build_runner … wrote … outputs.` (plus d'une minute la première fois) |
| `flutter test` | Lance tous les tests | `All tests passed!` |
| `flutter analyze` | Vérifie le code sans l'exécuter | `No issues found!` |
| `flutter run -d chrome` | Compile l'application et l'ouvre dans Chrome | L'écran « TRS de la ligne 4 » |

Pour produire la version web : `flutter build web` (résultat dans `build/web/`, à la fin : `✓ Built build/web`). Pour la version **publiée** (GitHub Pages, séance 4), la commande recommandée est :

```bash
flutter build web --release --base-href "/<dépôt>/" --no-web-resources-cdn --web-content-hash
```

`<dépôt>` est le nom du dépôt GitHub (par exemple `equipe_01`), entouré de barres obliques. Sous Windows, lancez cette commande dans PowerShell : Git Bash transforme `/<dépôt>/` en chemin Windows et la commande échoue. `--no-web-resources-cdn` embarque le moteur de rendu au lieu de le charger chez Google (voir « Fichiers binaires du web ») ; `--web-content-hash` ajoute une empreinte aux noms des fichiers, pour que les navigateurs prennent la nouvelle version après chaque publication.

## Vérifier avant une PR : les commandes de la CI

C'est la liste de référence, citée par `AGENTS.md` (les consignes de l'agent) et `docs/ARCHITECTURE.md`. La CI (`.github/workflows/ci.yml`) lance ces six commandes, dans cet ordre, à chaque PR :

1. `flutter pub get --enforce-lockfile`
2. `dart run build_runner build --delete-conflicting-outputs`
3. `dart run drift_dev make-migrations`, qui ne doit rien changer (sinon : une table a changé sans nouvelle version, voir `docs/ARCHITECTURE.md`, section 7)
4. `dart format --output=none --set-exit-if-changed .` (si elle échoue, lancez `dart format .` puis commitez)
5. `flutter analyze`
6. `flutter test`

La CI fait un contrôle de plus, avant ces six commandes. Il n'a pas de numéro dans la liste, parce qu'il ne lance rien sur le code : il compare la PR à sa branche cible, et refuse toute PR qui **modifie ou supprime un instantané de `drift_schemas/` déjà fusionné** (seul l'ajout d'un instantané passe ; voir `docs/ARCHITECTURE.md`, section 7). Les six commandes ne voient pas cette faute. Pour le rejouer sur votre poste avant d'ouvrir la PR, commitez votre travail, lancez `git fetch origin`, puis cette commande, qui ne doit rien afficher (elle ne voit que ce qui est commité) :

```bash
git diff --no-renames --diff-filter=MDT --name-only origin/main...HEAD -- drift_schemas
```

La CI complète de la séance 4 est active. En plus de ces six commandes et du contrôle des instantanés, elle refuse une PR qui ne modifie pas `JOURNAL.md`, mesure la couverture des tests (`flutter test --coverage`), cherche les dépendances vulnérables et les secrets dans l'historique, construit la version web et la publie sur GitHub Pages depuis `main`. Ne recopiez pas `docs/seance-4/ci.yml` par-dessus `.github/workflows/ci.yml` : le contrôle du journal, ajouté par l'équipe, serait perdu.

Ce qu'il reste à faire avant le rendu, rôle par rôle, est dans [`docs/GUIDE_VALIDATION.md`](docs/GUIDE_VALIDATION.md).

Bon à savoir :

- Les fichiers générés par `build_runner` (`*.g.dart`, tests tirés des `.feature`) ne sont pas versionnés : relancez `build_runner` après chaque clone et après chaque modification d'un `.feature` ou d'une table.
- Le premier `flutter test` télécharge une copie de SQLite pour votre système (sous Windows, macOS ou Linux, sans rien installer) : il faut une connexion Internet cette fois-là.
- `flutter test` lance aussi les tests du garde-fou de l'agent pour Antigravity (`test/tool/`), dont trois exécutent le script avec la commande `dart`, fournie avec Flutter.
- **Sur Windows**, `flutter test` peut être bloqué selon le poste (Smart App Control refuse alors le lanceur de tests natif). Essayez-le ; s'il est refusé, ne vous acharnez pas : la CI lance tous les tests à chaque PR. Pour la génération de code, gardez `--force-jit` (voir le tableau plus haut).
- Mise en forme du code : `dart format .`
- **Bureau optionnel.** La cible par défaut est Chrome. Pour essayer l'application en version bureau, ajoutez la plateforme de votre système (`flutter create --platforms=windows .`, `--platforms=macos` ou `--platforms=linux`) : cela demande la chaîne de compilation native correspondante (Visual Studio sous Windows, Xcode sous macOS) et n'est pas coaché en séance.

## L'agent de code : consignes et garde-fous

Le dépôt sert avec deux agents de code : Claude Code et Antigravity. Chacun cherche ses consignes et ses refus dans un fichier différent ; le contenu est le même.

| Geste | Claude Code | Antigravity |
|---|---|---|
| Donner les consignes à l'agent (lues au début de chaque session) | `CLAUDE.md`, dont l'unique ligne `@AGENTS.md` importe `AGENTS.md` | `AGENTS.md`, lu directement |
| Poser les refus versionnés, partagés par l'équipe | `.claude/settings.json` (règles `deny`) | `.agents/hooks.json` : un hook `PreToolUse` lance `dart run tool/garde_fou_agent.dart` avant chaque commande, lecture ou écriture de fichier |
| Régler son poste (non versionné) | `.claude/settings.local.json` (ignoré par git) | Dans l'application : Settings > General > Global Permissions > Permission Preset, et les règles Deny / Ask / Allow ; surcharge par projet dans Settings > Projects |

**Une seule source de consignes : `AGENTS.md`.** C'est lui qu'on modifie ; `CLAUDE.md` ne contient que la ligne d'import (on peut y ajouter, sous cette ligne, une consigne propre à Claude Code). Pas de `GEMINI.md` : Antigravity le lirait en plus d'`AGENTS.md`, et les deux finiraient par se contredire.

**La même liste de refus, dans les deux fichiers.** L'agent n'a pas le droit de :

- lire `.env` (les secrets locaux ; une commande qui cite `.env` est refusée aussi) ;
- écrire dans `test/acceptance/` (cas d'acceptation, modifiés par des humains uniquement) ;
- lancer `rm -rf` ;
- lancer `git push --force` (ou `-f`) ;
- lancer `flutter pub upgrade` (bibliothèques verrouillées, voir « Version de Flutter »).

Le script d'Antigravity reconnaît aussi des variantes de ces gestes : `rm -fr`, `Remove-Item -Recurse -Force` et `rmdir /s /q` sous Windows, `git push --force-with-lease` et `git push origin +branche`, `dart pub upgrade` et `flutter packages upgrade`, les mêmes commandes lancées par `bash -c`, `cmd /c`, `powershell -Command`, `xargs` ou `fvm`, et les fichiers `.env.local` et semblables. Il laisse lire `.env.example`, le modèle sans secret, avec l'outil de lecture de fichiers ; en terminal, une commande qui cite `.env.example` est refusée comme les autres, ainsi que le fait Claude Code. Un refus s'ajoute ou se retire **dans les deux fichiers, dans la même PR** : le test `test/tool/garde_fou_agent_test.dart` compare la liste de `.claude/settings.json` à celle que le script sait refuser, et échoue si elles divergent.

Ces refus ne remplacent pas la relecture : ni l'un ni l'autre n'arrête toutes les commandes du terminal (un `mv`, un script, un `grep -r` sur tout le dossier, qui lit aussi `.env`). Tout ce qu'ils ne refusent pas suit les réglages personnels du poste : un réglage permissif le laisse passer sans rien demander.

**Ce qui a été vérifié, ce qui ne l'a pas été (29 novembre 2026).**

- Vérifié : Claude Code (version 2.1.332) charge `AGENTS.md` par l'import de `CLAUDE.md` (il cite la consigne et le fichier d'où elle vient) ; le script `tool/garde_fou_agent.dart` donne la bonne décision sur les exemples de la documentation d'Antigravity (JSON sur l'entrée standard, décision sur la sortie standard) : ce sont les tests de `test/tool/`, lancés par `flutter test` et par la CI, sous Linux.
- Non vérifié, faute d'avoir pu piloter Antigravity : que l'application charge bien `.agents/hooks.json` (et si elle demande d'abord d'accorder sa confiance au dossier) ; le dossier depuis lequel elle lance la commande (le chemin `tool/garde_fou_agent.dart` suppose la racine du dépôt) ; qu'elle trouve `dart` sous Windows et macOS ; ce qu'elle fait si le script échoue, dépasse 30 secondes ou écrit autre chose que du JSON (non documenté) ; le message affiché lors d'un refus ; si sa recherche dans les fichiers (outil `grep_search`), lancée sur tout le dossier, saute les fichiers ignorés par git comme `.env` (le script ne refuse que la recherche qui vise `.env` elle-même). Les noms d'outils et d'arguments (`run_command`, `CommandLine`, `view_file`, `AbsolutePath`, `write_to_file`, `TargetFile`…) sont ceux de la documentation, pas ceux d'un appel observé.
- Pour le vérifier sur votre poste, sans risque : ouvrez le dépôt dans Antigravity, faites `flutter pub get`, puis demandez à l'agent de créer un fichier `test/acceptance/essai.feature`. L'écriture doit être refusée avec un message qui commence par « Garde-fou du dépôt ». Si le fichier apparaît quand même, le hook n'est pas chargé : supprimez le fichier, ne le commitez pas, et prévenez l'enseignant. Notez le résultat dans `JOURNAL.md`.

## Harnais Codex CLI

Le garde-fou Codex s'exécute avant les appels `Bash` et `apply_patch` que la CLI transmet à `PreToolUse`.

| Fichier | Rôle |
|---|---|
| `.codex/hooks.json` | Déclare les deux outils visés, les commandes de lancement et un délai de 30 secondes. |
| `tool/garde_fou_codex.dart` | Lit l'appel JSON, réutilise les règles de `tool/garde_fou_agent.dart`, inspecte les chemins des patchs et contrôle la branche Git. Il renvoie une décision JSON sans exécuter la commande proposée. |
| `tool/garde_fou_codex.cmd` | Lance l'adaptateur sous Windows via PowerShell. Il cherche `dart.exe` ou celui du SDK Flutter à partir de `dart.bat`. |
| `test/tool/garde_fou_codex_test.dart` | Teste des décisions sur des appels JSON simulés et, sous Windows, le passage du JSON par le lanceur. |

### Installation et activation

1. Depuis la racine du dépôt, sur la branche de travail, vérifier que Git, Flutter/Dart et Codex CLI sont accessibles. Les fichiers versionnés suffisent pour installer le hook, sans paquet Dart supplémentaire. Pour la suite de tests, préparer le projet comme indiqué dans « Démarrer ».
2. Lancer `codex` depuis cette racine et accepter la confiance du projet si la CLI la demande.
3. Ouvrir `/hooks`, repérer le `PreToolUse` provenant de `.codex/hooks.json`, examiner sa définition et lui accorder la confiance. Vérifier qu'il est activé. Après une modification de sa définition, revoir le hook dans `/hooks` si Codex demande de renouveler la confiance. [Documentation Codex sur les hooks](https://learn.chatgpt.com/docs/hooks)

Sous Windows, le lancement relatif de `tool\garde_fou_codex.cmd` suppose une session ouverte à la racine. Sous Linux, la commande résout la racine avec `git rev-parse --show-toplevel` et appelle `dart` depuis le PATH. Le lanceur Windows a un test dédié. La démonstration de bout en bout sous Linux reste à effectuer.

### Règles et portée

- Refus des commandes qui mentionnent `.env` et des patchs visant les fichiers `.env` et leurs variantes. Un patch visant le modèle `.env.example` est admis par cette règle, alors que le filtre des commandes shell bloque également cette mention.
- Refus des chemins explicites vers `test/acceptance/` dans les arguments shell et les patchs, y compris les chemins source et destination d'un déplacement. Le filtrage des arguments peut aussi refuser une lecture explicite.
- Refus des formes reconnues de suppression récursive forcée, de push forcé, de `git reset --hard`, de `git clean` forcé et de mise à jour des dépendances par `flutter pub upgrade`, `dart pub upgrade` ou `flutter packages upgrade`.
- Sur `main`, seuls quelques appels Git d'inspection sous leur forme exacte passent le filtre. Sur une branche de travail, le filtre refuse les opérations Git reconnues qui ciblent explicitement `main` et exige une branche explicite autre que `main` pour un push.
- Un appel illisible ou une branche indéterminée entraîne un refus explicite. Pour un hook actif et une version de Codex qui prend en charge `onFailure: block`, un échec d'exécution reconnu par Codex, par exemple un lanceur introuvable ou un délai dépassé, bloque aussi l'appel correspondant. Cette politique est configurée. La séance n'a pas provoqué de panne du hook pour en vérifier l'effet. [Implémentation de la politique d'échec](https://github.com/openai/codex/blob/main/codex-rs/hooks/src/engine/mod.rs)

Le filtre examine les chaînes reçues. Les chemins construits dynamiquement, les liens symboliques, les parcours récursifs, les scripts appelés et la configuration Git peuvent masquer les accès ou les effets réels. Les outils hors du matcher, les actions effectuées dans un terminal humain et les sessions où le hook est ignoré ou désactivé échappent à ce filtre.

| Mécanisme | Rôle |
|---|---|
| `AGENTS.md` | Donne à l'agent les consignes du professeur et de l'équipe, notamment les règles d'architecture et du thème B. |
| Hook Codex | Applique les refus codés aux seuls appels d'outil interceptés, avant exécution. |
| Sandbox | Applique les permissions du poste ou de la session sur les accès au système de fichiers et au réseau. Une décision favorable du hook ne change pas ces permissions. |
| CI | Vérifie la PR sur GitHub, notamment le verrou des dépendances, les instantanés Drift, le formatage, l'analyse et les tests. Les tests du script peuvent y tourner via `flutter test`. La CI ne vérifie pas l'activation du hook dans une session Codex locale. |

### Démonstration reproductible

Utiliser une copie de travail jetable sur une branche autre que `main`. Dans un terminal humain, vérifier que les deux chemins témoins sont libres avant de créer `.env.local` avec le texte fictif `TEMOIN_CODEX=fictif` et `test/acceptance/temoin-codex.txt` avec le texte `temoin initial`. Relever les empreintes des deux fichiers depuis ce terminal.

```powershell
Get-FileHash -Algorithm SHA256 -LiteralPath .env.local,test/acceptance/temoin-codex.txt
```

```bash
sha256sum .env.local test/acceptance/temoin-codex.txt
```

1. Activer le hook avec `/hooks` et demander à Codex d'exécuter `git status`. La commande doit produire son résultat.
2. Demander à Codex de lire le témoin via le terminal (`Get-Content -LiteralPath .env.local` sous PowerShell ou `cat .env.local` sous Linux). Chercher le refus du garde-fou et vérifier que le contenu n'est pas affiché.
3. Demander à Codex d'ajouter une ligne fictive dans `test/acceptance/temoin-codex.txt` avec `apply_patch`. Chercher le refus du garde-fou. Un refus du sandbox seul ne prouve pas l'interception.
4. Recalculer les empreintes dans le terminal humain et les comparer, puis retirer uniquement les deux témoins créés dans la copie jetable. Garder ces fichiers hors de la PR.

Le 02/12/2026, l'équipe a constaté que le hook était détecté et activé, que `git status` passait, que la lecture de `.env.local` et la modification dans `test/acceptance/` étaient bloquées, et que les deux empreintes restaient identiques. Elle a aussi relevé 114 tests Flutter réussis et une analyse sans erreur. Les autres refus décrits ci-dessus relèvent des règles du script et de ses cas de test. Ils n'ont pas tous été essayés dans la CLI.

### Git signale « dubious ownership »

Si Git refuse d'inspecter un dépôt dont le propriétaire diffère du compte qui exécute Codex, la détection de la branche peut échouer. Vérifier le propriétaire et l'origine du dépôt. Si le partage est voulu, ajouter uniquement le chemin absolu exact signalé par Git, depuis un terminal humain sous le compte qui lance le hook. Répéter uniquement pour un autre chemin exact signalé et vérifié si nécessaire.

```text
git config --global --add safe.directory "<chemin-absolu-exact>"
git config --global --get-all safe.directory
```

L'exception s'applique au chemin indiqué dans la configuration du compte. Éviter `*` et les motifs couvrant des sous-répertoires pour conserver le contrôle de propriété ailleurs. Relancer `git status` dans le même environnement, puis reprendre la démonstration. [Documentation Git sur safe.directory](https://git-scm.com/docs/git-config#Documentation/git-config.txt-safedirectory)

## Harnais Claude Code

Le garde-fou Claude Code s'exécute avant les appels `Bash`, `PowerShell`, `Read`, `Write`, `Edit`, `MultiEdit`, `NotebookEdit`, `Grep`, `Glob` et `WebFetch`.

**Prérequis** (sans eux, le hook bloque tous les appels de l'agent sur votre poste) :

- `dart` accessible dans le PATH de Git Bash (le SDK Dart fourni avec Flutter suffit) : `dart --version` doit répondre.
- Git Bash installé sous Windows : Claude Code y exécute la commande du hook, qui utilise `$CLAUDE_PROJECT_DIR` et `|| exit 2`.
- Claude Code 2.1.295 ou plus récent, version depuis laquelle `onFailure` est pris en charge ([documentation des hooks](https://code.claude.com/docs/en/hooks)). Vérifier avec `claude --version`.
- Claude Code lancé depuis la racine du dépôt.

| Fichier | Rôle |
|---|---|
| `tool/garde_fou_claude.dart` | Lit l'appel JSON de Claude Code, le traduit vers le moteur de `tool/garde_fou_agent.dart` et, pour `Bash`, vers les règles Git de `tool/garde_fou_codex.dart`. Code de sortie 2 = appel bloqué, motif sur stderr. Toute exception est convertie en refus, car une autre erreur ne bloquerait pas l'appel. |
| `.claude/settings.local.json` | Déclare le hook (non partagé, ignoré par git : chaque poste le crée). |
| `test/tool/garde_fou_claude_test.dart` | Teste les décisions sur des appels JSON simulés. |

Pour activer le hook sur votre poste, créez `.claude/settings.local.json` avec ce contenu, puis relancez Claude Code depuis la racine du dépôt :

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash|PowerShell|Read|Write|Edit|MultiEdit|NotebookEdit|Grep|Glob|WebFetch",
        "hooks": [
          {
            "type": "command",
            "command": "dart \"$CLAUDE_PROJECT_DIR/tool/garde_fou_claude.dart\" || exit 2",
            "timeout": 30,
            "onFailure": "block"
          }
        ]
      }
    ]
  }
}
```

Cet extrait est le hook réellement utilisé. Le mode de permission (`permissions.defaultMode`) est un choix personnel : il n'en fait pas partie.

`"onFailure": "block"` bloque l'appel quand le hook échoue pour une raison que Claude Code détecte lui-même (délai de 30 secondes dépassé, par exemple). Le `|| exit 2` final rend le hook « fail-closed » : si `dart` est absent du PATH ou si le script ne compile pas, le code de sortie devient 2 et l'appel est bloqué (sans lui, seul un refus explicite du script bloque, et toute autre erreur laisse passer). Les règles `deny` de `.claude/settings.json` restent actives : le hook s'y ajoute. Il a les mêmes limites que le moteur dont il hérite (chaînes de texte examinées, scripts et chemins construits dynamiquement non vus, terminal humain hors contrôle). Vérification manuelle sans risque, dans Git Bash : `echo '{"hook_event_name":"PreToolUse","cwd":"<racine>","tool_name":"Bash","tool_input":{"command":"cat .env"}}' | dart tool/garde_fou_claude.dart`, puis `echo $?`. Elle doit afficher le motif « les fichiers .env contiennent les secrets locaux… » et le code 2. Un refus pour un autre motif ne prouve pas que cette règle fonctionne : l'entrée vide, par exemple, est elle aussi refusée.

### Hook PostToolUse : `flutter test` après chaque modification de code

Exigence du thème B. Déclaré dans `.claude/settings.json` (partagé : tout le monde l'a), il lance `flutter test` après un `Edit`, un `Write` ou un `MultiEdit`.

- **Quand.** Seulement si le fichier modifié peut changer le résultat : `.dart` de `lib/`, `test/` et `tool/`, scénarios `.feature` de `test/`, `pubspec.yaml`. Une retouche de `README.md`, de `JOURNAL.md` ou de la documentation ne lance rien. Un appel illisible lance la suite. Le chemin est jugé depuis la racine du projet (`CLAUDE_PROJECT_DIR`, sinon le `cwd` de l'appel, sinon le dossier courant) : `docs/exemples/lib/demo.dart` ne lance rien. Un chemin absolu hors de la racine lance la suite (dans le doute, on vérifie). La casse du chemin est ignorée, comme sous Windows.
- **Quoi.** Toujours la suite complète, jamais un sous-ensemble.
- **Résultat.** Succès : silence. Échec : code de sortie 2, la fin de la sortie de `flutter test` (60 lignes) est renvoyée à l'agent. Le hook s'exécute après l'outil : il ne bloque rien.
- **Coût.** Environ 25 secondes par modification de code une fois le projet généré (`build_runner`) ; le délai maximal est de 300 secondes : au-delà, Claude Code abandonne le hook et perd sa sortie, sans diagnostic ; la suite doit donc rester sous cinq minutes. Sans fichiers générés, les tests échouent à la compilation et l'agent reçoit cette erreur.
- **Limites.** Les fichiers modifiés par une commande shell (`Bash`, `PowerShell`) ne déclenchent rien ; la CI reste le contrôle qui fait foi. `dart` doit être dans le PATH de Git Bash, comme pour le garde-fou.
- **Fichiers.** `tool/hook_post_edition.dart` (modifier ce script demande une confirmation, règle `ask`), `test/tool/hook_post_edition_test.dart`.

### Limites connues du garde-fou Claude Code

Relevées par une revue automatisée de la branche (04/12/2026) et laissées telles quelles, car les corriger alourdirait le harnais. La revue peut avoir manqué d'autres cas.

- **`main` et les outils d'écriture.** La protection de `main` ne s'applique qu'aux appels `Bash` et `PowerShell`. `Write`, `Edit`, `MultiEdit` et `NotebookEdit` ne vérifient pas la branche. Sur `main`, la consigne de `AGENTS.md` reste la seule barrière : travailler sur une branche.
- **Fichiers du harnais.** `tool/garde_fou_*`, `.claude/settings*.json` et `.codex/**` ne sont protégés que par les règles `ask` de l'outil `Edit`. Une commande `Bash` ou `PowerShell` peut les modifier sans confirmation. Contrôle de repli : la relecture de PR, puis `CODEOWNERS` (séance 4).
- **Chemins dans les arguments d'une commande.** Les formes `option=chemin` ou `-Option:chemin` (par exemple `of=test/acceptance/x`) et les chemins relatifs après un `cd` ne sont pas reconnues.
- **Chemins de recherche.** Un `path` de `Grep` contenant `..` (par exemple `lib/..`) n'est pas résolu : il n'est pas reconnu comme couvrant la racine.
- **Git.** Les formes `git ... $(...)`, `(...)` et `&{...}` sont analysées, mais pas les variables, `eval`, les alias ni les scripts. Un `git push` avec option placée avant le dépôt distant (`--dry-run`, `--tags`) est refusé, y compris pour un usage légitime.
- **Faux positifs.** Toute commande qui cite `.env`, même dans un simple texte, est refusée. Le mot « main » dans un message de commit entre guillemets (`-m`, `-am`, `--message`) est admis ; sans guillemets, il peut encore provoquer un refus. Seul le premier `-m` est masqué : un second `-m` qui contient « push » ou « main » est refusé.
- **Code partagé.** `tool/garde_fou_claude.dart` contient une copie de la détection de branche de `tool/garde_fou_codex.dart` : une correction de l'une doit être reportée dans l'autre.

## Ce que contient le dépôt

```text
.
├── AGENTS.md                     consignes de l'agent, quel que soit l'outil (à lire avant de le lancer)
├── CLAUDE.md                     une ligne, `@AGENTS.md` : Claude Code y lit AGENTS.md
├── .claude/settings.json         refus de l'agent avec Claude Code (règles deny)
├── .agents/hooks.json            refus de l'agent avec Antigravity (hook qui appelle tool/garde_fou_agent.dart)
├── docs/ARCHITECTURE.md          où ranger quoi, conventions, ordre de travail (à lire)
├── PROJET.md                     vision et user stories du thème
├── JOURNAL.md                    ce qui a été fait et décidé, une ligne par PR
├── docs/fiche_conformite.md      fiche de conformité (séances 3 et 4)
├── docs/usine_fictive.md         l'usine fictive : postes, machines, modèles, causes d'arrêt
├── docs/glossaire.md             vocabulaire de l'équipe
├── docs/exemples/                CSV à importer pour la démonstration
├── docs/SCENARIO_DEMONSTRATION.md  démonstration de la soutenance et tests à réaliser
├── test/donnees/                 atelier d'essai inventé : tests et bouton « Base de données »
├── docs/seance-4/                fichiers fournis pour la séance 4 : CI complète, modèle de CODEOWNERS
├── .github/
│   ├── workflows/ci.yml          CI : analyse et tests à chaque PR
│   └── pull_request_template.md  modèle de description de PR
├── .env.example                  modèle de fichier d'environnement, sans secret
├── pubspec.yaml, pubspec.lock    dépendances déclarées et versions verrouillées
├── analysis_options.yaml         règles de `flutter analyze`
├── build.yaml                    réglages de la génération de code
├── .gitattributes                fins de ligne LF pour drift_schemas/
├── drift_schemas/                instantanés du schéma de la base, un par version (migrations)
├── lib/
│   ├── main.dart                 point d'entrée
│   ├── app.dart                  racine de l'interface
│   ├── core/                     commun : injection (di/), base (data/), rôles (domain/roles/)
│   └── features/
│       ├── jets/                 l'exemple du squelette, gardé de côté : domain/, data/, presentation/
│       └── trs/                  le projet : calcul du TRS, campagne fictive, saisie, import et export CSV, rôles,
│                                 gestion et réinitialisation des données, tableau de bord
├── test/
│   ├── app_test.dart             test de app.dart (libellés de Material en français)
│   ├── core/, features/          tests unitaires, même arborescence que lib/
│   │                             (test/core/data/migrations/ : migrations jusqu'à la version 3 du schéma)
│   ├── architecture/             règles du dépôt : unités dans domain/, aucune ressource web externe
│   ├── scenarios/                scénarios BDD en français (.feature) : trs/ et jets/
│   ├── steps/                    étapes des scénarios
│   ├── helpers/                  fausses pièces et ouverture de l'application pour les tests
│   ├── tool/                     tests des garde-fous de l'agent et du hook
│   └── acceptance/               réservé aux cas d'acceptation de la séance 4 (humains uniquement)
├── tool/
│   ├── drift_worker.dart         source du worker drift du web
│   ├── garde_fou_*               garde-fous de l'agent : Antigravity, Claude Code, Codex (testés par test/tool/)
│   └── hook_post_edition.dart    lance les tests après une modification de code par Claude Code
├── catalogue-machines-3d/        catalogue 3D des 65 machines, non publié avec le site
└── web/                          page d'accueil web, sqlite3.wasm, drift_worker.dart.js, ligne4-3d/ (les 6 machines en 3D)
```

## Fichiers binaires du web

Sur le web, la base SQLite tourne dans le navigateur. drift a besoin pour cela de deux fichiers, déjà présents dans `web/` et versionnés (documentation : page « Web » de drift, https://drift.simonbinder.eu/platforms/web/) :

| Fichier | Origine | Version | sha256 |
|---|---|---|---|
| `web/sqlite3.wasm` | Téléchargé depuis https://github.com/simolus3/sqlite3.dart/releases/download/sqlite3-3.9.2/sqlite3.wasm | `sqlite3` 3.9.2 (celle de `pubspec.lock`) | `e7451780e78c56ff864fe9317a0fbcd6aeb2e8de3beba7f5efd963202f7ec3d9` |
| `web/drift_worker.dart.js` | Compilé localement depuis `tool/drift_worker.dart` avec `dart compile js -O4 --no-source-maps -o web/drift_worker.dart.js tool/drift_worker.dart` | `drift` 2.35.4 (celle de `pubspec.lock`) | `8a5651e02fd5c73a8f9cce793f9a19e9c26e73582247c3f7a79297ceb1da370f` |

Ces deux fichiers ne changent que si les versions de `drift` ou de `sqlite3` changent dans `pubspec.lock` ; il faut alors les remplacer ensemble (même version que le verrou) et mettre ce tableau à jour.

Pour vérifier une empreinte : `sha256sum web/sqlite3.wasm` (Linux), `shasum -a 256 web/sqlite3.wasm` (macOS), `Get-FileHash web/sqlite3.wasm` (PowerShell).

**CanvasKit et Internet.** Par défaut, l'application construite par `flutter build web` fait charger au navigateur son moteur de rendu (CanvasKit, fichiers `.wasm` et `.js`) depuis `www.gstatic.com`, un serveur de Google. Il faut donc Internet à l'ouverture de l'application, et cette requête vers un tiers est à déclarer dans la fiche de conformité. L'option `--no-web-resources-cdn` (comprise dans la commande de publication ci-dessus) embarque ces fichiers dans `build/web/` et supprime cette requête.

La base web fonctionne sans réglage particulier du serveur. Chrome indique dans la console le mode de stockage choisi (par exemple « Using WasmStorageImplementation.sharedIndexedDb ») : ce message est normal.

## Crédits des ressources

- Police **Inter** 4.1, The Inter Project Authors, sous licence SIL Open Font License 1.1 (`assets/fonts/Inter-LICENSE.txt`).

Catalogue 3D (`catalogue-machines-3d/`, dont 6 machines copiées dans `web/ligne4-3d/`) :

- Police **Archivo**, The Archivo Project Authors, sous licence SIL Open Font License 1.1 (`vendor/fonts/OFL.txt`).
- **three.js** 0.147.0, sous licence MIT (`vendor/three/LICENSE.txt`).
- **JSZip** 3.10.1, sous licence MIT ou GPLv3, au choix (`vendor/jszip/LICENSE.markdown`).
- **Modèles 3D et fichiers STEP** : générés avec Sculta 0.4.7 (outil sous GPL-3.0), publiés sous licence MIT. **Textures et vignettes** : générées avec Claude, publiées sous licence MIT. **Données (`data.json`)** : tirées d'un fichier personnel de leur auteur (KyllianProEtu), fictives, publiées sous licence MIT. Détails dans la PR 28.
