# Projet de l'équipe n° 06 : le TRS de la ligne 4 (thème B)

> Tâches de chacun, échéances et preuves attendues avant le rendu : [`docs/GUIDE_VALIDATION.md`](docs/GUIDE_VALIDATION.md).

## Vision

- Pour qui : la responsable amélioration continue d'un fabricant fictif de sous-ensembles électroniques (personnage fictif), pour la ligne 4.
- Quel problème : le TRS est recalculé à la main dans un tableur et change d'un jour à l'autre selon celui qui compte.
- Quel outil : un calcul du TRS par poste et par quart, avec la même formule pour tous, sa décomposition (disponibilité, performance, qualité) et la répartition des pertes.
- Pour combien de temps : une campagne de mesure (par exemple un trimestre), puis export CSV, archivage du dépôt et arrêt du service.
- Ce que l'outil ne fera pas : évaluer une personne, ni devenir un système de pilotage d'atelier. Toutes les données sont fictives.

## User stories proposées

### Stories du socle (obligatoires)

Ces stories ne se choisissent pas : elles font partie du socle commun. L'équipe les planifie, elle ne les écarte pas.

- S1. En tant que responsable, je veux créer, consulter, modifier et supprimer les postes, les quarts, les OF, les déclarations et les arrêts (CRUD, écrans Flutter dans Chrome), afin de préparer et de tenir la campagne de mesure. Si l'équipe est en retard, le CRUD se limite à la création et à la lecture.
- S2. En tant que responsable ou opérateur, je veux que mes droits dépendent de mon rôle : le `responsable` lit, importe, exporte et corrige ; l'`operateur` déclare uniquement sur les quarts de son poste. La garde `RequireRole` (couche domain) est testée par un test de refus.
- S3. En tant que responsable, je veux que le TRS d'un poste pour un quart applique les six règles du clou niveau 1 (voir les stories de règle ci-dessous), afin que la formule soit la même pour tous. Les cas d'acceptation sont écrits avant le code de l'agent.
- S4. En tant qu'équipe, nous voulons un jeu de démonstration (6 postes, 90 quarts par poste, environ 3 000 déclarations et arrêts, dont le quart de nuit du 24 au 25 octobre 2026) généré avec une graine fixe, afin de montrer l'outil sans aucune donnée réelle.
- S5. En tant que responsable, je veux importer les déclarations de production depuis un fichier CSV (un seul fichier, pendant le sprint) et lire le rapport des lignes rejetées avec leur motif, afin de ne pas tout ressaisir.

### À choisir pour commencer

> L'équipe en retient 3 à 5 pour les premières séances, ajuste le texte et décide. Les sous-règles du clou non retenues ici restent à livrer plus tard : le clou niveau 1 est obligatoire. Les stories écartées restent ici, barrées, avec la raison dans « Décisions de l'équipe ».

1. En tant que responsable, je veux décrire les postes et créer les quarts, afin de préparer la campagne de mesure.
2. ~~En tant que responsable, je veux saisir un ordre de fabrication (OF) avec son temps de cycle idéal, afin que la performance se calcule sur une base connue.~~ Reportée au sprint (voir « Décisions de l'équipe »).
3. ~~En tant qu'opérateur, je veux déclarer les pièces produites et rebutées d'un quart et ses arrêts, uniquement sur les quarts de mon poste, afin que le temps perdu soit compté de la même façon par tous.~~ Reportée au sprint (voir « Décisions de l'équipe »).
4. En tant que responsable, je veux consulter la disponibilité d'un poste pour un quart, afin de savoir où le temps se perd (règles 2 et 3).
5. En tant que responsable, je veux consulter la performance et la qualité d'un quart, afin de comparer les postes avec les mêmes règles (règles 4 et 5). La performance est plafonnée à 100 % et le drapeau `performance_plafonnee` indique que le plafond a joué.
6. En tant que responsable, je veux consulter le TRS d'un poste pour un quart avec sa décomposition, afin d'obtenir un chiffre ou un « non calculable » sans erreur (règle 6 et cas dégénérés). Le temps d'ouverture est la durée réelle du quart calculée à partir des horodatages UTC, sans constante de 480 (règle 1) ; la nuit du changement d'heure, du 24 au 25 octobre 2026, dure 540 minutes (cas 8).

Autre idée de l'énoncé, non reprise ci-dessus : voir les causes d'arrêt classées par minutes perdues.

## Première user story conseillée

Story 4 de la liste « À choisir pour commencer », limitée à la disponibilité (règles 2 et 3 de l'énoncé) : sans déclaration et sans performance. Elle sert de première story en séance 3, en TDD et en BDD.

Critères d'acceptation :

- Un quart de 480 minutes avec une pause de 30 minutes, une panne de 45 minutes et un changement de série de 15 minutes : temps requis 450 minutes, temps de marche 390 minutes, disponibilité affichée 86,7 %.
- Un quart du mardi 6 octobre 2026, de 06:00 à 14:00 heure de Paris, avec une panne de 13:30 à 14:30 : l'arrêt est tronqué à 30 minutes, disponibilité affichée 93,8 %.
- Un quart de 480 minutes sans aucun arrêt : disponibilité affichée 100,0 %.

## Avancement

Au 04/12/2026, sur une branche de travail, pas encore fusionné dans `main`.

| Story | État | Reste à faire |
|---|---|---|
| 4 (disponibilité) | Lue en base pour le quart choisi (`/disponibilite`) ; chevauchement des arrêts corrigé (union des intervalles, deux tests) | Validation de la règle de chevauchement par le gardien produit |
| 5 (performance et qualité) | Codée et testée, mêmes conditions | Valider les hypothèses ci-dessous contre l'énoncé |
| 6 (TRS complet) | Calcul et cas non calculables codés et testés, nuit de 540 minutes testée | Cas d'acceptation (humains) ; valider les cas dégénérés |
| 1 (postes et quarts), 2 (OF), S1, S2, S4, S5 | Faites ; modification et suppression des postes, OF, quarts et déclarations sur l'écran `/gestion` (PR 31) | Validation par l'équipe |

Au 16/12/2026, sur la branche `feat/socle-trs`, pas encore fusionnée dans `main` (`main` contient déjà les PR 19, 20, 22 et 25). Contenu : base version 3 (tables de la PR 22 : postes, quarts, OF, déclarations, arrêts, machines, modèles, temps par machine, composants) ; campagne fictive de 6 postes × 90 quarts du 1er au 30 octobre 2026, temps de cycle repris de `docs/usine_fictive.md` ; saisie des quarts, OF, pièces et arrêts ; import CSV avec motifs de rejet ; tableau de bord calculé sur la base ; rôles `responsable` et `operateur` avec garde dans les cas d'usage et tests de refus ; export CSV des TRS, réservé au responsable. Le bouton « Disponibilité du quart » du tableau ouvre `/disponibilite` pour le quart affiché, lu en base (`QuartsRepositoryDrift`, PR 25). Reste : validation par l'équipe ; les cas limites du TRS restent à trancher (voir plus bas).

À trancher par le gardien produit : `calculerTrsDuQuart` (écran d'accueil) applique les cas limites de l'énoncé (temps de marche nul ou aucune pièce : composantes à 0, TRS 0), alors que l'écran `/disponibilite` les affiche encore « non calculables » (dernière hypothèse ci-dessous).

À savoir pour la démonstration : TRS = pièces bonnes × temps de cycle idéal / temps requis. Allonger une panne baisse D et remonte P, donc le TRS ne bouge pas tant que P reste sous 100 % ; modifier un arrêt planifié ou les pièces le change.

Hypothèses de calcul, à valider par le gardien produit :

- Arrêts planifiés : `pause`, `maintenance_preventive`, `etalonnage`.
- Performance : somme (temps de cycle idéal × pièces produites) / temps de marche.
- Qualité : (pièces produites − rebutées) / pièces produites.
- TRS : disponibilité × performance plafonnée × qualité, arrondi à la fin seulement.
- « Non calculable » : temps requis nul (disponibilité, TRS), temps de marche nul (performance, TRS), aucune pièce produite (qualité, TRS) ; un quart sans déclaration affiche performance, qualité et TRS non calculables.

## Rôles dans l'équipe

L'équipe 06 compte 5 membres : chacun tient un rôle distinct, présenté ci-dessous. Dans une équipe de 3, les rôles se cumulent ; dans une équipe de 5, le dernier rôle s'ajoute. Dans tous les cas, chacun relit au moins une PR d'un autre membre.

| Rôle | Ce qu'il tient | Identifiant GitHub |
|---|---|---|
| Gardien produit | ce fichier, le glossaire d'équipe ([`docs/glossaire.md`](docs/glossaire.md)), les cas d'acceptation | legoasduffkillian-cmyk |
| Gardien des données | modèle, migrations, seed, import CSV, fuseaux et UTC | evancomaguennou |
| Gardien du harnais et de la CI | `AGENTS.md`, garde-fous de l'agent (permissions et hooks : `.claude/settings.json`, `.agents/hooks.json`), test d'architecture sur les unités, GitHub Actions | Swarty199 |
| Gardien conformité (équipe de 4 ou 5) | fiche de conformité, anonymisation des opérateurs, contact avec le RSSI | baptoeuf |
| Gardien de la démonstration (équipe de 5) | README testé à froid, jeu de données du quart de nuit, scénario de démonstration | KyllianProEtu |

## Mesures de conformité obligatoires

Elles sont comprises dans les 15 à 20 h de charge d'équipe.

- Aucun identifiant d'opérateur n'est stocké dans les données métier (seul le compte de connexion existe).
- Consigne affichée dans le formulaire des arrêts : aucun nom dans le commentaire d'arrêt, complétée par une revue en audit croisé des commentaires de la base de démonstration.
- Agrégation par poste et par quart, jamais par personne ; journal technique sans nom.

## Ce que l'outil ne fera pas / limites

- Il ne sert qu'une campagne de mesure : à la fin, export CSV des TRS, archivage du dépôt et arrêt du service.
- Il n'est pas un MES : les événements de production viennent de fichiers CSV importés.
- Il n'a pas d'authentification réelle : un utilisateur courant fictif porte l'un des deux rôles, `responsable` ou `operateur`.
- Il n'évalue jamais une personne : agrégation par poste et par quart, jamais par personne, aucun identifiant d'opérateur dans les données métier, aucun nom dans les commentaires d'arrêt.
- Le TRS est un indicateur d'aide à la décision, pas une sanction automatique.
- Aucune donnée réelle d'usine : le dépôt et le build web sont publics.
- Une mise en usage réelle demanderait une nouvelle fiche de conformité, une nouvelle validation du RSSI et l'information-consultation du CSE.

## Décisions de l'équipe

Une ligne par décision : date, ce qui est décidé, qui a décidé, pourquoi.

- 04/12/2026 : l'équipe 06 compte 5 membres ; la fiche de conformité passe au gardien conformité, la ligne « Gardien produit et conformité » devient « Gardien produit », pour qu'un seul membre en réponde.
- 04/12/2026 : stories retenues pour commencer : 4 (disponibilité, première story en séance 3), 5 (performance et qualité), 6 (TRS complet et cas dégénérés), qui forment ensemble le clou niveau 1 obligatoire, et 1 (postes et quarts), qui fournit les quarts à calculer. Stories 2 et 3 reportées au sprint : elles relèvent du CRUD du socle (S1), obligatoire, et le calcul se teste d'abord sans elles, sur des données en mémoire. Proposition à valider par l'équipe en relecture de cette PR.
- 04/12/2026 : stories 4, 5 et 6 codées sur des données en mémoire, avec les hypothèses de la section « Avancement » ; hypothèses proposées par l’agent, à valider par l’équipe en relecture.
- 16/12/2026 : causes d'arrêt de l'usine fictive : `changement_serie` aux postes 1, 2 et 4 ; `etalonnage` au poste 5 ; pas de cause `reglage`. Décidé dans l'issue #21 par evancomaguennou, sur proposition de Swarty199 : la cause `reglage` n'existe pas dans la table des arrêts, et l'ajouter demanderait une migration.
- 16/12/2026 : temps par machine validés, et répartition égale des volumes entre les trois modèles. Accord du gardien produit sur les temps, et accord de l'équipe dans l'issue #21. Les composants par modèle et les machines ajoutées restent à valider par le gardien produit.
- 22/12/2026 : KyllianProEtu peut fusionner ses propres PR sans l'approbation d'un autre membre, CI verte. Accord écrit de l'enseignant, transmis le 22/12/2026 par KyllianProEtu : il autorise à changer les contraintes de validation de ses PR. C'est une exception à la règle du cours, qui demande une relecture par quelqu'un d'autre que l'auteur. Réglage GitHub : KyllianProEtu ajouté aux exceptions de la protection de `main` ; une approbation et la CI restent obligatoires pour les autres membres, et la CI le reste pour lui. Pour les PR des autres membres, rien ne change : son approbation suffit, comme celle de tout autre membre ; si l'auteur a écrit d'attendre quelqu'un, cette demande reste valable. Raison : les membres ne travaillent pas aux mêmes moments et les PR attendent.
