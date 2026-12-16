# Glossaire de l'équipe 06

Ce glossaire fixe le sens des mots du projet. Quand un mot a un sens précis ici, on l'emploie avec ce sens partout : documents, tests, code.

Statut : version 1, proposée par le gardien produit, à valider par l'équipe en relecture de PR. Toutes les données du projet sont fictives.

Les six règles de calcul du TRS sont celles de l'énoncé du projet. Les formules données ci-dessous sont les formules usuelles de l'indicateur : en cas d'écart, l'énoncé fait foi.

## Production et TRS

| Terme | Définition | Exemple |
|---|---|---|
| **TRS** (taux de rendement synthétique) | Indicateur qui mesure l'efficacité d'un poste pendant un quart. Il se calcule par poste et par quart, avec la même formule pour tous : TRS = disponibilité × performance × qualité. | — |
| **Disponibilité** | Temps de marche divisé par temps requis : part du temps requis pendant laquelle le poste produit. | 390 / 450 = 86,7 % |
| **Performance** | Temps de cycle idéal × pièces produites, divisé par le temps de marche. Plafonnée à 100 %. | Si le plafond joue, le drapeau `performance_plafonnee` est levé. |
| **Qualité** | Part des pièces bonnes parmi les pièces produites. | (produites − rebutées) / produites |
| **Pièce produite** | Pièce sortie d'un poste pendant un quart, bonne ou rebutée. | — |
| **Pièce rebutée** | Pièce produite qui ne respecte pas la spécification. Elle entre dans les pertes de qualité. | — |
| **Non calculable** | Résultat affiché quand le TRS ne peut pas être calculé, par exemple parce que le temps requis est nul. Ce n'est pas une erreur. | — |

## Temps d'un quart

| Terme | Définition | Exemple |
|---|---|---|
| **Temps d'ouverture** | Durée réelle du quart, calculée à partir des horodatages UTC de début et de fin. Ce n'est jamais une constante. | Quart de nuit du 24 au 25 octobre 2026 : 540 min |
| **Pause** | Temps prévu sans production, retiré du temps d'ouverture. | 30 min |
| **Temps requis** | Temps d'ouverture moins les pauses. Base de la disponibilité. | 480 − 30 = 450 min |
| **Arrêt** | Période sans production sur un poste, avec une cause et une durée. Un arrêt qui déborde du quart est tronqué à ses bornes. | Panne de 13 h 30 à 14 h 30 sur un quart fini à 14 h : tronquée à 30 min |
| **Temps de marche** | Temps requis moins la durée des arrêts. | 450 − 45 − 15 = 390 min |

## Ligne, postes et quarts

| Terme | Définition | Exemple |
|---|---|---|
| **Ligne 4** | Ligne de production étudiée, fictive, de l'entreprise HotVision (site de Nantes). Elle compte six postes. | — |
| **Poste** | Un des six postes de la ligne 4 : une machine automatique surveillée par un opérateur. Le TRS se calcule par poste. | Poste 5 : banc d'étalonnage |
| **Quart** | Période de travail d'un poste : matin, après-midi ou nuit (trois quarts par jour, en 3x8). | Quart du mardi 6 octobre 2026, de 06 h à 14 h |
| **Campagne de mesure** | Période de collecte des données de production. Environ 30 jours, soit 90 quarts par poste. | — |
| **Goulot** | Poste qui fixe le rythme de la ligne, car c'est le plus lent. Ici, le banc d'étalonnage. | 25 s, 32 s ou 40 s selon le capteur |
| **Temps de cycle idéal** | Temps nécessaire pour produire une pièce sans aucun arrêt, en secondes. Celui de la ligne est celui du goulot. | 25 s pour le CT-12 |
| **Changement de série** | Arrêt pour passer d'un capteur à un autre : il faut changer les composants aux postes 1, 2 et 4. | 10 à 20 min (proposition) |
| **Cause d'arrêt** | Catégorie d'un arrêt, saisie avec lui. | `changement_serie`, `attente_matiere` |
| **Ordre de fabrication (OF)** | Commande de production : produit, quantité et temps de cycle idéal. Reporté au sprint. | — |
| **Déclaration** | Donnée de production d'un quart : pièces produites et rebutées. Saisie par un opérateur, ou importée depuis un fichier CSV. | — |

## Personnes et accès

| Terme | Définition | Exemple |
|---|---|---|
| **Opérateur** | Personne qui surveille une machine. Les données métier ne contiennent aucun identifiant d'opérateur : on parle de poste, jamais de personne. | — |
| **Chef de quart** | Responsable d'une équipe pendant son quart. Il répartit les opérateurs sur les machines et ne travaille pas sur une machine. | — |
| **Rôle `responsable`** | Accès qui lit, importe, exporte et corrige les données. | — |
| **Rôle `operateur`** | Accès qui déclare la production et les arrêts, uniquement sur les quarts de son poste. | — |
| **Donnée agrégée** | Donnée calculée par poste et par quart, jamais par personne. | — |

## Méthode et code

| Terme | Définition | Exemple |
|---|---|---|
| **Story** | Besoin formulé ainsi : « En tant que… je veux… afin de… ». | — |
| **Socle** | Stories obligatoires S1 à S5 : CRUD, rôles, TRS, jeu de démonstration, import CSV. | — |
| **Clou niveau 1** | Ensemble obligatoire : stories 4 (disponibilité), 5 (performance et qualité) et 6 (TRS complet). La story 1 fournit les quarts à calculer. | — |
| **Cas d'acceptation** | Exemples concrets avec leur valeur attendue, qui décrivent une story. Ils sont écrits avant le code. Ils sont dans `test/acceptance/`. | Quart de 480 min, pause 30 min, panne 45 min, changement de série 15 min : disponibilité 86,7 % |
| **Jeu de démonstration** | Données fictives générées avec une graine fixe : 6 postes, 90 quarts par poste. | — |
| **Suffixe `Min`** | Dans le code, une durée en minutes entières. | `tempsRequisMin` |
| **Suffixe `S`** | Dans le code, un temps de cycle idéal en secondes. | `cycleIdealS` |
| **Arrondi d'affichage** | Arrondi au dixième de point de pourcentage, les demis vers le haut. Aucun arrondi dans les calculs, qui restent exacts (sans `double`). | 86,66 % → 86,7 % |

## Sigles

| Sigle | Signification |
|---|---|
| TRS | Taux de rendement synthétique |
| OF | Ordre de fabrication |
| CRUD | Créer, lire, modifier, supprimer |
| TDD | Développement guidé par les tests : un test qui échoue, puis le code minimal qui le fait passer |
| BDD | Scénarios écrits en français (fichiers `.feature`) |
| UTC | Temps universel coordonné : les horodatages du projet sont en UTC |
| CSV | Fichier de données à colonnes séparées |
| MES | Manufacturing execution system : logiciel de suivi de la production en atelier (le projet n'en est pas un) |

## Mettre à jour ce glossaire

Le gardien produit tient ce glossaire. Ajouter ou modifier un terme passe par une PR, avec une ligne dans `JOURNAL.md`.
