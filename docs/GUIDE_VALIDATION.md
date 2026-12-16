# Guide de validation du site : qui fait quoi avant le rendu

Ce guide traduit les exigences du livre du cours en tâches pour l'équipe 06. Chacun y trouve sa part, la preuve attendue et la section du livre à relire.

**Source :** le livre du cours, *Ingénierie logicielle à l'ère de l'IA agentique*, version 1.7.1. Le livre est sous droits réservés et ce dépôt est public : il n'est donc ni joint ni recopié ici. Ouvrez votre exemplaire à la section indiquée (§). En cas de différence entre ce guide et le livre, le livre fait foi.

## Les dates

| Quand | Ce qui est attendu | Livre |
|---|---|---|
| Ven. 18/12/2026, 18 h | Fiche de conformité v1 dans une PR (« demande de validation RSSI ») ; issue de point d'étape en 5 lignes : fait, reste, qui fait quoi, quand | § 2.5 |
| Du 19/12/2026 au 03/01/2027 | Vacances, aucun travail imposé | § 2.5 |
| Ven. 22/01/2027 au plus tard | Réponse écrite du RSSI ; gel des fonctionnalités le soir | § 2.5, § 31.3 |
| Mer. 27/01/2027, 18 h | Tag `v1.0-rc` et dossier de rendu | § 31.4, § 31.5 |
| Jeu. 28/01/2027, avant 9 h | Annonce des PR tirées au sort pour l'oral | § 33.3 |
| Ven. 29/01/2027, 13 h 45 | Corrections bloquantes, tag `v1.0`, soutenance | § 31.9, § 32 |

## Les tâches par rôle

Les rôles viennent de [`PROJET.md`](../PROJET.md). Une case se coche dans une PR, quand la preuve existe. État de départ : `main` au 16/12/2026.

### Gardien produit (legoasduffkillian-cmyk)

- [ ] Écrire soi-même, sans l'agent, les 8 cas d'acceptation du thème B dans `test/acceptance/calculer_le_trs.feature`. Relecture ligne à ligne : evancomaguennou. Preuve : `flutter test test/acceptance` affiche 8 réussites. Livre : § 18.10 (tableau des cas), § 26.6 à 26.10.
- [ ] Trancher les cas limites. Le livre donne un TRS de 0 sans pièce produite ou sans temps de marche, et « non calculable » seulement si le temps requis est nul. L'écran `/disponibilite` et `test/scenarios/trs/trs.feature` disent autre chose. Preuve : une ligne dans « Décisions de l'équipe ». Livre : § 18.10, règle 6.
- [ ] Mettre à jour « Avancement » dans `PROJET.md` et y écrire ce que l'équipe abandonne. Livre : § 31.3.

### Gardien des données (evancomaguennou)

- [ ] Relire les cas d'acceptation du gardien produit.
- [ ] Ajouter le test du refus d'un fichier CSV de plus de 200 Ko : c'est le seul refus d'import sans test trouvé au 16/12/2026. Livre : § 18.10, § 28.4.
- [ ] Relire les commentaires d'arrêt du jeu de démonstration : aucun nom. Livre : § 18.10.

### Gardien du harnais et de la CI (Swarty199)

- [ ] Garder la CI verte, et vérifier qu'elle l'est sur le commit tagué. Livre : § 31.5.
- [ ] Vérifier que l'agent ne peut toujours pas écrire dans `test/acceptance/`. Livre : § 26.9.
- [ ] Tenir `AGENTS.md` à jour. Livre : § 33.8.

### Gardien conformité (baptoeuf)

- [ ] Terminer les 13 rubriques de [`fiche_conformite.md`](fiche_conformite.md) à partir du brouillon de la [PR 33](https://github.com/b-fontaine/equipe_06/pull/33) : lever les points « À CONFIRMER », mettre à jour ce qui a été fusionné depuis. Livre : § 29.4, § 29.6.
- [ ] Reporter la réponse du RSSI (date, décision, conditions) à la rubrique 13, puis ouvrir une issue par condition. Livre : § 29.9.

### Gardien de la démonstration (KyllianProEtu)

- [ ] Faire suivre le README, sur un poste neuf, à une personne qui ne l'a pas écrit : moins de 10 minutes. Livre : § 31.6.
- [ ] Préparer la démonstration : import du CSV de la nuit du 24 octobre, saisie d'un arrêt, lecture du TRS et du Pareto. Attention : allonger une panne ne change pas le TRS tant que la performance reste sous 100 % (voir `PROJET.md`). Livre : § 18.10, § 32.4.
- [ ] Préparer un plan de secours et une répétition chronométrée. Livre : § 32.5, § 32.10.

### Toute l'équipe

- [ ] Ouvrir l'issue de point d'étape.
- [ ] Faire l'audit de l'équipe 02, traiter celui que fera l'équipe 05 : une issue par constat, corrigé avec un test ou justifié. Livre : § 28.6 à 28.9.
- [ ] Documenter deux vraies erreurs de l'agent dans des PR portant l'étiquette `erreur-agent` : ce qu'il a fait, la preuve, la suite donnée. Ne pas en inventer. Livre : § 32.7.
- [ ] Remplir temps estimé, temps réel et retouches dans chaque PR. Une durée inconnue s'écrit « non mesuré ». Livre : § 32.7.
- [ ] Savoir expliquer chaque PR que l'on a ouverte ou approuvée. Livre : § 33.3 à 33.7.

## La note et ses preuves

Barème : § 2.7 et § 33.8 du livre.

| Critère | Points | Où est la preuve |
|---|---|---|
| Fonctionnalité | 3 | Démonstration, `PROJET.md`, résultat de `test/acceptance/` |
| Process git et équipe | 2 | PR relues, test avant le code, deux cas `erreur-agent` |
| Harnais et tests | 2 | `AGENTS.md`, `.claude/settings.json`, `test/` |
| Données et conformité | 3 | Migrations, jeu fictif, fiche, réponse du RSSI |
| Qualité, sécurité et livraison | 3 | CI, issues d'audit, README, site publié |
| Soutenance | 1 | Démonstration, plan de secours, mesures |
| Compréhension orale (individuel) | 4 | Deux questions par personne |
| Contribution vérifiée (individuel) | 2 | Trois PR tirées au sort, avis des pairs |

## Le site est prêt quand

- [ ] les 8 cas d'acceptation sont verts, sans test supprimé ni assoupli ;
- [ ] la CI est verte sur le commit tagué ;
- [ ] le [site publié](https://b-fontaine.github.io/equipe_06/) correspond à ce commit ;
- [ ] le README a été suivi à froid en moins de 10 minutes ;
- [ ] la fiche contient ses 13 rubriques et la réponse écrite du RSSI ;
- [ ] les constats d'audit sont corrigés ou justifiés ;
- [ ] le dossier de rendu est complet : dépôt, README, `AGENTS.md`, `docs/ARCHITECTURE.md`, fiche, `JOURNAL.md`, PR avec leur suivi.

## À demander à l'enseignant

- La version évaluée est-elle `v1.0-rc` ou `v1.0` ?
- `docs/ARCHITECTURE.md` doit-il tenir en une page, alors que le modèle fourni est plus long ?
