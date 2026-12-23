# Guide de l'équipe 06 : planning et tâches par rôle

Ce guide dit à chacun quoi faire, avec quelles données, pour quand et avec quelle preuve, jusqu'à la soutenance du 29/01/2027.

**Comment s'en servir**

1. Repérez votre rôle dans le planning.
2. Ouvrez votre fiche : elle donne vos données de travail et vos tâches numérotées.
3. Faites une branche et une PR par tâche. Cochez la case dans cette PR, quand la preuve existe.

**Source :** le livre du cours, *Ingénierie logicielle à l'ère de l'IA agentique*, version 1.7.1. Il est sous droits réservés et ce dépôt est public : il n'est ni joint ni recopié ici. Ouvrez votre exemplaire à la section indiquée (§). En cas de différence, le livre fait foi.

**Statut :** proposition à valider par l'équipe. Les échéances **en gras** viennent du cours ; les autres sont proposées ici et se discutent. État de départ : 17/12/2026.

## Planning

Les codes (P1, D1…) renvoient aux fiches plus bas.

| Période | Produit | Données | Harnais et CI | Conformité | Démonstration | Équipe |
|---|---|---|---|---|---|---|
| 17 et 18/12 | | | | C1 | | E1 |
| 19/12 au 03/01 | Vacances | Vacances | Vacances | Vacances | Vacances | Vacances |
| 04 au 08/01 | P1, P2 | D1 | H1 | | S1 | E2 |
| 11 au 15/01 | P3 | D2, D3 | H2 | C2 | S2 | E2, E3 |
| 18 au 22/01 | P4 | | H3 | C3 | S3 | E3 |
| 25 au 27/01 | | | H4 | | S4 | E4 |
| 28 et 29/01 | | | H5 | | S5 | E5 |

Échéances fixées par le cours :

| Quand | Ce qui est attendu | Livre |
|---|---|---|
| **Ven. 18/12/2026, 18 h** | Fiche de conformité v1 en PR (« demande de validation RSSI ») et issue de point d'étape | § 2.5 |
| **Ven. 22/01/2027 au plus tard** | Réponse écrite du RSSI ; gel des fonctionnalités le soir | § 2.5, § 31.3 |
| **Mer. 27/01/2027, 18 h** | Tag `v1.0-rc` et dossier de rendu | § 31.4, § 31.5 |
| **Jeu. 28/01/2027, avant 9 h** | Annonce des PR tirées au sort pour l'oral | § 33.3 |
| **Ven. 29/01/2027, 13 h 45** | Corrections bloquantes, tag `v1.0`, soutenance | § 31.9, § 32 |

Ce qui bloque un autre rôle :

- P1 (cas écrits) avant P3 (cas verts).
- P2 (cas limites tranchés) avant S2 (scénario de démonstration).
- C1 (fiche envoyée) avant C3 (réponse du RSSI).
- S1 (README à froid) avant H4 (tag `v1.0-rc`).

## Gardien produit : legoasduffkillian-cmyk

**Vos données**

| Donnée | Où |
|---|---|
| Stories, hypothèses, décisions | [`PROJET.md`](../PROJET.md) |
| Définitions (TRS, temps requis, temps de marche…) | [`docs/glossaire.md`](glossaire.md) |
| Règles de calcul codées | [`trs_du_quart.dart`](../lib/features/trs/domain/regles/trs_du_quart.dart) |
| Scénarios déjà écrits | [`test/scenarios/trs/`](../test/scenarios/trs/) |
| Cas d'acceptation, à écrire | [`test/acceptance/`](../test/acceptance/README.md) |

**Vos tâches**

- [ ] **P1, pour le 08/01.** Écrire soi-même, sans l'agent, les 8 cas du thème B dans `test/acceptance/calculer_le_trs.feature`. Preuve : PR brouillon, relue ligne à ligne par evancomaguennou, avec 8 échecs attendus. Livre : § 18.10, § 26.6 à 26.10.
- [x] **P2, pour le 08/01.** Trancher les cas limites. Le livre donne un TRS de 0 sans pièce produite ou sans temps de marche, et « non calculable » seulement si le temps requis est nul. Fait le 23/12 : tous les écrans et les tests suivent cette règle (voir « Avancement » de `PROJET.md`). Preuve : une ligne datée dans « Décisions de l'équipe ». Livre : § 18.10, règle 6.
- [ ] **P3, pour le 15/01.** Faire passer les 8 cas, sans en assouplir un seul. Preuve : `flutter test test/acceptance` affiche 8 réussites. Livre : § 26.9.
- [ ] **P4, pour le 22/01.** Mettre à jour « Avancement » et écrire ce que l'équipe abandonne. Le socle ne s'abandonne pas. Preuve : PR sur `PROJET.md`. Livre : § 31.3.

## Gardien des données : evancomaguennou

**Vos données**

| Donnée | Où |
|---|---|
| Tables et version de la base (version 3) | [`base_de_donnees.dart`](../lib/core/data/base_de_donnees.dart) |
| Campagne fictive : 6 postes, 90 quarts par poste, du 1er au 30 octobre 2026 | [`campagne_fictive.dart`](../lib/features/trs/data/campagne_fictive.dart) |
| Usine : postes, machines, temps de cycle, causes d'arrêt | [`docs/usine_fictive.md`](usine_fictive.md) |
| Import CSV : limite de 200 Ko et motifs de rejet | [`importer_declarations.dart`](../lib/features/trs/domain/usecases/importer_declarations.dart) |
| Export CSV des TRS | [`exporter_trs.dart`](../lib/features/trs/domain/usecases/exporter_trs.dart) |
| Conversions d'unités (arrêts en minutes, cycles en secondes) | [`unites.dart`](../lib/core/unites.dart) |

**Vos tâches**

- [ ] **D1, pour le 08/01.** Relire P1 ligne à ligne en refaisant les calculs à la main. Preuve : revue de la PR. Livre : § 26.6.
- [ ] **D2, pour le 15/01.** Ajouter le test du refus d'un fichier CSV de plus de 200 Ko : aucun test trouvé au 16/12/2026. Le code compte des caractères, pas des octets : décider si cela convient. Preuve : test vert. Livre : § 18.10, § 28.4.
- [ ] **D3, pour le 15/01.** Relire les commentaires d'arrêt du jeu fictif : aucun nom de personne. Preuve : résultat noté dans la PR. Livre : § 18.10.

## Gardien du harnais et de la CI : Swarty199

**Vos données**

| Donnée | Où |
|---|---|
| Consignes données à l'agent | [`AGENTS.md`](../AGENTS.md) |
| Permissions et hooks | [`.claude/settings.json`](../.claude/settings.json), [`.agents/hooks.json`](../.agents/hooks.json), [`tool/`](../tool/) |
| Contrôles automatiques | [`ci.yml`](../.github/workflows/ci.yml) |
| Tests d'architecture (60 et 3600 interdits, ressources externes) | [`test/architecture/`](../test/architecture/) |

**Vos tâches**

- [ ] **H1, pour le 08/01.** Vérifier que l'agent ne peut pas écrire dans `test/acceptance/`. Preuve : essai refusé, noté dans une PR. Livre : § 26.9.
- [ ] **H2, pour le 15/01.** Relire `AGENTS.md` et retirer ce qui est périmé. Vérifier aussi que `pubspec.lock` est versionné et qu'aucune requête SQL n'est construite en collant du texte saisi. Preuve : PR relue, résultats notés. Livre : § 33.8, § 28.8.
- [ ] **H3, pour le 22/01.** Annoncer le gel : après ce soir-là, plus de nouvelle fonctionnalité. Preuve : CI verte sur `main`. Livre : § 31.3.
- [ ] **H4, pour le 27/01, 18 h.** Poser le tag `v1.0-rc` sur `main`. Une seule personne le fait, sans jamais le forcer. Preuve : CI verte sur le commit tagué. Livre : § 31.5, § 31.6.
- [ ] **H5, le 29/01.** Poser le tag `v1.0` après les corrections bloquantes. Preuve : le site publié correspond au tag. Livre : § 31.9.

## Gardien conformité : baptoeuf

La [PR 36](https://github.com/b-fontaine/equipe_06/pull/36) propose une suppléance temporaire par Swarty199. Elle attend une relecture.

**Vos données**

| Donnée | Où |
|---|---|
| Fiche, 13 rubriques | [`docs/fiche_conformite.md`](fiche_conformite.md), brouillon dans la [PR 33](https://github.com/b-fontaine/equipe_06/pull/33) |
| Mesures obligatoires et limites de l'outil | [`PROJET.md`](../PROJET.md) |
| Rôles et droits (`responsable`, `operateur`) | [`garde_trs.dart`](../lib/features/trs/domain/roles/garde_trs.dart) |
| Aucun identifiant d'opérateur : à vérifier dans les tables | [`table_declarations_production.dart`](../lib/features/trs/data/table_declarations_production.dart), [`table_arrets.dart`](../lib/features/trs/data/table_arrets.dart) |

**Vos tâches**

- [ ] **C1, pour le 18/12, 18 h.** Lever les points « À CONFIRMER » de la PR 33 (date de suppression, pays et garanties d'hébergement, prompts de chacun), puis demander la validation du RSSI. Preuve : PR « demande de validation RSSI ». Livre : § 2.5, § 29.4, § 29.6.
- [ ] **C2, pour le 15/01.** Préparer les réponses aux trois questions du RSSI : où partent les prompts, qui peut contester un résultat, que devient l'outil à la fin. Relancer s'il n'a pas répondu. Preuve : réponses relues par un membre. Livre : § 29.7.5.
- [ ] **C3, pour le 22/01.** Reporter la réponse écrite du RSSI à la rubrique 13 (date, décision, conditions), puis ouvrir une issue par condition. Preuve : fiche à jour sur `main`. Livre : § 29.9.

## Gardien de la démonstration : KyllianProEtu

**Vos données**

| Donnée | Où |
|---|---|
| Installation et lancement | [`README.md`](../README.md) |
| Fichier à importer : nuit du 24 au 25 octobre 2026, 540 minutes | [`declarations_nuit_24_octobre.csv`](exemples/declarations_nuit_24_octobre.csv) |
| Site publié | <https://b-fontaine.github.io/equipe_06/> |
| Écrans | [`lib/features/trs/presentation/`](../lib/features/trs/presentation/) |

**Vos tâches**

- [ ] **S1, pour le 08/01.** Faire suivre le README, sur un poste neuf, à une personne qui ne l'a pas écrit. Preuve : moins de 10 minutes ; temps, date et système notés dans `JOURNAL.md`. Livre : § 31.4.2.
- [ ] **S2, pour le 15/01.** Écrire le scénario : importer le CSV, saisir un arrêt, lire le TRS et le Pareto, modifier une donnée. Allonger une panne ne change pas le TRS tant que la performance reste sous 100 % ; modifier les pièces le change. Preuve : scénario relu par un membre. Livre : § 18.10, § 32.4.
- [ ] **S3, pour le 22/01.** Préparer le secours : démonstration enregistrée (fichier gardé hors du dépôt) et départ d'une base vide, avec le jeu fictif et le CSV. Preuve : secours essayé une fois. Livre : § 32.5.
- [ ] **S4, pour le 27/01.** Répéter à cinq, au chronomètre. Preuve : durée notée. Livre : § 32.10.
- [ ] **S5, le 29/01.** Refaire la démonstration sur la version `v1.0` avant de passer. Livre : § 32.

## Toute l'équipe

- [ ] **E1, pour le 18/12, 18 h.** Ouvrir l'issue de point d'étape en 5 lignes : fait, reste, qui fait quoi, quand. Livre : § 2.5.
- [ ] **E2, pour le 15/01.** Terminer l'audit de l'équipe 02, prévu en séance 4 : une issue « [audit] » par constat. Aucune issue n'était visible au 16/12/2026. Livre : § 28.6 à 28.9.
- [ ] **E3, pour le 22/01.** Traiter les constats de l'équipe 05 : corriger en commençant par un test, ou justifier. Livre : § 28.9.
- [ ] **E4, pour le 27/01.** Documenter deux vraies erreurs de l'agent dans des PR portant l'étiquette `erreur-agent` : ce qu'il a fait, la preuve, la suite donnée. Ne pas en inventer. Livre : § 32.7.
- [ ] **E5, pour le 28/01.** Savoir expliquer chaque PR que l'on a ouverte ou approuvée. Livre : § 33.3 à 33.7.

À chaque PR :

- remplir temps estimé, temps réel et retouches ; une durée inconnue s'écrit « non mesuré » ;
- ajouter une ligne à la fin de `JOURNAL.md` ;
- lancer les six commandes du README ;
- demander la relecture d'un autre membre.

## Qui apporte quels points

Barème : § 2.7 et § 33.8 du livre.

| Critère | Points | Tâches qui le prouvent |
|---|---|---|
| Fonctionnalité | 3 | P1, P2, P3, S2 |
| Process git et équipe | 2 | E1, E4, PR relues |
| Harnais et tests | 2 | H1, H2, D2 |
| Données et conformité | 3 | D3, C1, C2, C3 |
| Qualité, sécurité et livraison | 3 | H3, H4, H5, S1, E2, E3 |
| Soutenance | 1 | S3, S4, S5 |
| Compréhension orale (individuel) | 4 | E5 |
| Contribution vérifiée (individuel) | 2 | Trois PR tirées au sort, avis des pairs |

## Le site est prêt quand

- [ ] les 8 cas d'acceptation sont verts, sans test supprimé ni assoupli (P3) ;
- [ ] la CI est verte sur le commit tagué et le site publié y correspond (H4, H5) ;
- [ ] le README a été suivi à froid en moins de 10 minutes (S1) ;
- [ ] la fiche contient ses 13 rubriques et la réponse écrite du RSSI (C3) ;
- [ ] les constats d'audit sont corrigés ou justifiés (E3) ;
- [ ] le dossier de rendu est complet : dépôt, README, `AGENTS.md`, `docs/ARCHITECTURE.md`, fiche, `JOURNAL.md`, PR avec leur suivi.

## À demander à l'enseignant

- La version évaluée est-elle `v1.0-rc` ou `v1.0` ?
- `docs/ARCHITECTURE.md` doit-il tenir en une page, alors que le modèle fourni est plus long ?
