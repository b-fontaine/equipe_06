# Journal de l'équipe

Ce fichier garde la mémoire du projet : où l'on en est, ce que l'on a décidé et ce que l'on a appris. Il est écrit pour quelqu'un qui aurait tout oublié : vous dans quelques semaines, ou un coéquipier absent. Le gardien du harnais le tient à jour. Aucun nom complet, aucune adresse, aucune donnée réelle : le dépôt est public.

## État courant (à compléter : date et séance)
- Où on en est : équipe n° X, thème à compléter ; état du dépôt et des postes ; PR fusionnées.
- Prochaine étape : à compléter.
- Commandes clés : flutter pub get · dart run build_runner build --delete-conflicting-outputs · flutter test · flutter run -d chrome.
- Décisions : à compléter.
- Reste à faire : à compléter.

## Décisions et apprentissages

Une entrée par décision ou par apprentissage : date, ce qui a été décidé ou appris, pourquoi.

2026-12-04 10:53:06 — evancomaguennou — demande : règle de journal pour chaque PR, avec contrôle CI — fait : section « Journal » dans AGENTS.md, contrôle CI sur JOURNAL.md dans les PR (branche docs/regle-journal-ci).

2026-12-04 11:32:46 — legoasduffkillian-cmyk — PR 13 : gamme de capteurs CT-12, CT-15, CT-20 — ajout de la gamme de capteurs dans docs/usine_fictive.md
2026-12-04 11:38:33 — KyllianProEtu — tableau de bord TRS : ligne des 6 machines liée aux TRS, police Inter, gamme CT-12/15/20 — fait : vue 3D remplacée par les 6 machines de docs/usine_fictive.md (valeurs fictives, à remplacer) ; bras robotisé et dépendance model_viewer_plus retirés du code (le dossier assets/3d reste à supprimer à la main).
2026-12-04 11:32:46 — legoasduffkillian-cmyk — PR 15 : composants par modèle — ajout des composants fictifs dans docs/usine_fictive.md
2026-12-04 11:32:46 — legoasduffkillian-cmyk — PR 14 : gamme de fabrication et temps par machine — ajout de la gamme et des temps par machine dans docs/usine_fictive.md
### 04/12/2026 — `unites.dart` et test d'architecture (Claude Code)

- **Travaux.** `lib/core/unites.dart` reste minimal : `secondesParMinute` et `secondesDepuisMinutes` (entiers, sans `double`) ; aucune fonction ajoutée sans besoin identifié. Ajout de `test/architecture/litteraux_domain_test.dart` et du détecteur `test/helpers/litteraux_interdits.dart` : après retrait des commentaires et des chaînes, il repère les nombres isolés `60` et `3600` (`60.0` compris) ; le test d'architecture l'applique à tous les fichiers `lib/**/domain/**` et vérifie que son parcours n'est pas vide.
- **Décisions.** Détecteur vérifié sur des chaînes fictives (5 cas), sans modifier le code métier. Pas d'interdiction globale des `double` dans `domain/`.
- **TDD.** RED observé pour le test d'architecture : échec à la compilation (`Method not found: 'litterauxInterdits'`) avant l'écriture du détecteur. Aucune preuve de RED pour `unites_test.dart` (fourni déjà écrit).
- **Résultats (exécution locale).** 163 tests réussis, `flutter analyze` sans problème, `dart format .` sans changement. Aucun fichier `domain/` ne contient `60` ou `3600` à ce jour : les cas fictifs sont donc la preuve que le détecteur fonctionne.
- **Limites.** Chaînes triples et séparateurs `_` non gérés par le détecteur.
- **Apprentissage.** Le garde-fou local refuse toute commande Git mêlant une opération (`merge`, `checkout`…) et le mot `main`, y compris `git merge origin/main` depuis une branche de travail (faux positif, `tool/garde_fou_codex.dart`) ; la fusion a dû être lancée à la main dans le terminal.

2026-12-15 10:34:19 — KyllianProEtu — installation à froid et corrections — fait : README aligné sur l’application (premier écran, feature trs, tests sous Windows, publication depuis PowerShell) ; tableau de bord TRS sans mot coupé ni badge tronqué (cartes D, P, Q, liste des machines, tableau par poste, Pareto), avec un test de lisibilité à 800, 1024 et 1366 px.
2026-12-15 10:40:46 — KyllianProEtu — le TRS est l’affichage du projet, les jets de dé ne sont que l’exemple générique — fait : bouton « Jets de dé » retiré du tableau de bord, titre du site « TRS de la ligne 4 », README et ARCHITECTURE.md alignés ; code et tests des jets gardés, page accessible avec --dart-define=EXEMPLE_JETS=true.
2026-12-04 11:46:51 — evancomaguennou — demande : première story, disponibilité d’un poste pour un quart (règles 2 et 3) — fait : tests écrits avant le code, règle en arithmétique entière avec arrêts tronqués au quart, cas d’usage, Cubit et écran sur un quart fictif en mémoire ; chevauchement des arrêts non traité.
2026-12-04 11:55:24 — evancomaguennou — demande : avancer au maximum sur les stories et mettre à jour PROJET.md — fait : performance plafonnée, qualité, TRS et cas non calculables codés avec tests écrits avant le code, écran complété ; énoncé absent du dépôt, hypothèses notées dans PROJET.md.
2026-12-04 12:37:21 — evancomaguennou — demande : corriger le titre tronqué sur mobile et terminer la démarche — fait : accès au TRS déplacé dans un bouton flottant ; commits des tests puis du code, ordre reconstitué après coup pour le code des stories 4 à 6.
2026-12-04 12:46:49 — evancomaguennou — demande : terminer la démarche — fait : fusion de main (unités, tableau de bord TRS, composants) dans la branche, conflits de app.dart et JOURNAL.md résolus en gardant les deux côtés ; 184 tests réussis en local.
2026-12-15 10:22:01 — Swarty199 — activer la CI complète de la séance 4 et CODEOWNERS — fait : ci.yml repris de docs/seance-4 en gardant le contrôle de JOURNAL.md (ajouts : couverture, osv-scanner, gitleaks, site web, publication) ; CODEOWNERS sur test/acceptance/ (legoasduffkillian-cmyk et evancomaguennou) ; README mis à jour (branche feat/ci-complete).
2026-12-16 09:14:05 — legoasduffkillian-cmyk — glossaire d'équipe et rôles de l'équipe, en une seule PR — fait : docs/glossaire.md créé ; section « Rôles dans l'équipe » de PROJET.md complétée (5 membres, glossaire ajouté au gardien produit).
2026-12-16 09:27:09 — legoasduffkillian-cmyk — harmoniser les temps de cycle de la ligne 4 — fait : colonne « Temps de cycle idéal » de docs/usine_fictive.md remplie avec les temps proposés du tableau « Temps par machine » (CT-12 / CT-15 / CT-20) ; plus aucun « à définir » dans ce tableau.

2026-12-16 08:40:36 — evancomaguennou — demande : résoudre le conflit de JOURNAL.md à la fusion de main (CI complète, 91803ac) — fait : les deux côtés gardés dans l'ordre, marqueurs retirés, fusion committée.

2026-12-16 09:35:24 — KyllianProEtu — demande : vérifier les données fictives de l'usine et mettre en place le socle du site TRS — fait : règle complète du TRS, base version 2 avec migration, campagne fictive 6 × 90 quarts, saisie, import CSV avec motifs de rejet, tableau de bord calculé ; décidé : changement de série aux postes 1 et 2, cas limites de l'énoncé sur l'écran d'accueil (branche feat/socle-trs).
2026-12-16 09:42:47 — KyllianProEtu — demande : récupérer les nouveautés de l'équipe et mettre le socle à jour — fait : main et les branches des PR 20 et 22 fusionnées dans feat/socle-trs ; décidé : la base de la PR 22 (version 3) remplace celle du socle, un seul jeu de démonstration (pièces calculées sur le temps de marche, tickets sur les pannes, nuit du 24 octobre à importer).
2026-12-16 09:43:32 — evancomaguennou — demande : jeu de démonstration fictif et base en version 3 (machines, modèles, temps par machine, composants, d'après docs/usine_fictive.md) — fait : tables machines, modèles, temps de cycle par machine et composants ajoutées, migration depuis la version 2 ; jeu chargé à graine fixe (6 postes, 90 quarts par poste, goulots 25, 32 et 40 s) ; 179 tests réussis en local ; ligne restaurée après l'intégration de main, qui l'avait remplacée.
2026-12-16 09:54:01 — evancomaguennou — demande : story 4, disponibilité d'un quart lue en base (suite de la PR 22 fusionnée) — fait : quartsRepositoryDrift lit un quart choisi, ses arrêts et ses déclarations ; la disponibilité calculée sur ce quart donne 86,7 % ; stories-trs intégrée dans la branche, conflit de JOURNAL.md résolu en gardant les deux côtés ; 219 tests réussis en local.
2026-12-16 10:06:55 — KyllianProEtu — demande : récupérer les nouveautés de l'équipe et mettre nos modifications à jour — fait : rôles responsable et opérateur, export CSV des TRS, refus testés ; main fusionné (PR 20 et 22 déjà dans main), conflit de JOURNAL.md résolu en gardant les deux côtés.
2026-12-16 10:31:39 — KyllianProEtu — demande : committer et pousser la PR du socle TRS — fait : fusion de main (PR 19, 20, 22 et 25) dans feat/socle-trs ; rôles responsable et opérateur, export CSV des TRS, disponibilité d'un quart lue en base depuis le tableau de bord ; conflit de JOURNAL.md résolu en gardant les deux côtés ; 264 tests réussis.
2026-12-16 10:26:05 — Swarty199 — demande : finaliser le contrôle du site publié (fiche Q, étape 7) sur le commit 48c4206 — fait : geste 1 vérifié (constante fictive retrouvée en clair dans le bundle compilé, copie temporaire, dépôt et production intacts) ; geste 2 partiellement vérifié (aucune valeur sensible trouvée, seul le modèle d'exemple d'environnement existe, pas de vrai seed de base, données fictives de démonstration dans le bundle, empreinte d'une seconde compilation locale différente du site publié, cause non déterminée) ; geste 3 vérifié sur le build local (aucun fichier d'environnement ; confirme l'absence de fichiers de données métier séparés ; flutter.js.map présent sur le site publié, constaté) ; geste 4 vérifié au chargement initial du site publié (12 requêtes HTTP 200, toutes vers b-fontaine.github.io, aucune vers gstatic) ; vérification des contrôles obligatoires sur main effectuée : analyse-et-tests, securite, site-web, avec une approbation, publication exclue.
