# Usine fictive : HotVision, site de Nantes

Tout ce document est fictif. Aucun nom de personne réelle, aucune entreprise réelle, aucune donnée d'usine réelle. Les opérateurs sont désignés par des pseudonymes (« opérateur n° X »).

## L'entreprise

- **Nom** : HotVision (fictive).
- **Site** : Nantes, un seul site.
- **Effectif du site** : 45 salariés (voir « Organisation »). La campagne ne concerne qu'une ligne.

## Les produits

HotVision fabrique une gamme de trois capteurs de température (fictifs). Ils sont fabriqués sur la même ligne, la ligne 4. Seuls les composants changent selon le modèle.

| Modèle | Plage de mesure | Composants | Temps de cycle idéal |
|---|---|---|---|
| CT-12 | jusqu'à 120 °C | voir « Composants par modèle » | 25 s |
| CT-15 | jusqu'à 150 °C | voir « Composants par modèle » | 32 s |
| CT-20 | jusqu'à 200 °C | voir « Composants par modèle » | 40 s |

Passer d'un modèle à l'autre demande de changer les composants aux postes 1 (approvisionnement), 2 (brasage) et 4 (vissage) : ces arrêts relèvent de la catégorie `changement_serie` (décidé dans l'issue #21).

## La ligne 4

Une ligne, six postes, six machines automatiques. Chaque machine est surveillée par un opérateur (6 opérateurs au total). Le poste de conditionnement est le dernier de la ligne.

| n° | Poste | Machine | Rôle de l'opérateur | Temps de cycle idéal (s, CT-12 / CT-15 / CT-20) |
|---|---|---|---|---|
| 1 | Approvisionnement | Magasin robotisé de composants | recharge les bobines et bacs | 6 / 7 / 8 |
| 2 | Brasage | Îlot de brasage sélectif | change la pâte, surveille le programme | 22 / 26 / 30 |
| 3 | Contrôle visuel | Station de vision | traite les pièces rejetées | 8 / 8 / 9 |
| 4 | Vissage | Cobot de vissage | alimente en boîtiers et vis | 14 / 14 / 15 |
| 5 | Étalonnage et test | Banc d'étalonnage automatique | valide les écarts de mesure | **25 / 32 / 40** (goulot) |
| 6 | Conditionnement | Étiqueteuse et conditionneuse automatique | contrôle les étiquettes et les cartons | 10 / 10 / 10 |

Les temps de cycle idéaux sont en secondes (suffixe `S` dans le code). Ce sont les temps du tableau « Temps par machine » ci-dessous, validés par l'équipe dans l'issue #21 ; ils restent dans la fourchette du spec (20 à 60 s pour le produit entier).

## Gamme de fabrication (commun aux trois modèles)

| # | Étape | Machine |
|---|---|---|
| 1 | Approvisionnement : prélèvement des composants et kit | Magasin robotisé |
| 2 | Brasage sélectif des composants traversants | Îlot de brasage sélectif |
| 3 | Contrôle visuel après brasage | Station de vision |
| 4 | Vissage du boîtier et du capteur sur la carte | Cobot de vissage |
| 5 | Étalonnage et test fonctionnel (plusieurs points de mesure) | Banc d'étalonnage |
| 6 | Conditionnement et étiquetage | Étiqueteuse et conditionneuse |

## Temps par machine (secondes par pièce)

| Machine | CT-12 (120 °C) | CT-15 (150 °C) | CT-20 (200 °C) |
|---|---|---|---|
| 1. Magasin robotisé | 6 | 7 | 8 |
| 2. Brasage sélectif | 22 | 26 | 30 |
| 3. Station de vision | 8 | 8 | 9 |
| 4. Cobot de vissage | 14 | 14 | 15 |
| 5. Banc d'étalonnage | **25** | **32** | **40** |
| 6. Conditionneuse | 10 | 10 | 10 |
| **Goulot (temps de cycle idéal saisi dans le TRS)** | **25** | **32** | **40** |

- Le brasage est plus long pour les modèles plus chauds (profil de température plus long).
- L'étalonnage a plus de points de mesure pour les modèles plus chauds : c'est lui qui fixe le rythme de la ligne.
- Capacité théorique sur 8 h (480 min, sans arrêt) : CT-12, 1 152 pièces ; CT-15, 900 pièces ; CT-20, 720 pièces.
- Un changement de modèle dure 10 à 20 minutes aux postes 1, 2 et 4 (proposition, à compter comme `changement_serie`).

## Composants par modèle

Composants fictifs : aucune référence de fournisseur réel. Les quantités sont par pièce.

| Composant | CT-12 (120 °C) | CT-15 (150 °C) | CT-20 (200 °C) |
|---|---|---|---|
| Carte de commande | 1 (commune) | 1 (commune) | 1 (commune) |
| Élément sensible (thermistance) | CTN standard, plage 120 °C | CTN haute température, plage 150 °C | CTN haute température, plage 200 °C |
| Boîtier | ABS | polyamide renforcé | polymère haute température |
| Connecteur | standard 120 °C | 150 °C | 200 °C |
| Joint d'étanchéité | élastomère standard | silicone | fluoré (PTFE) |
| Pâte à braser | standard (SAC305) | standard (SAC305), profil plus long | à haute tenue thermique |
| Vis de fixation | inox | inox | inox renforcé |
| Étiquette de modèle | 1 | 1 | 1 |

- Les composants communs (carte, petits composants passifs, étiquette) restent identiques d'un modèle à l'autre.
- Le changement de modèle impose de changer le boîtier, le connecteur, le joint et l'élément sensible : d'où les 10 à 20 minutes de changement aux postes 1, 2 et 4.

## Catalogue 3D des machines

`catalogue-machines-3d/` contient 65 machines de production fictives (M-01 à M-65) : fiche technique, modèle 3D animé et fichier STEP. Il sert de bibliothèque de machines pour l'usine : `data.json` porte les fiches. Le TRS ne l'utilise pas dans ses calculs ; la table `machine` de la base ne change pas.

Le catalogue n'est pas publié avec le site : seules les 6 machines ci-dessous le sont, copiées dans `web/ligne4-3d/`.

Modèle le plus proche pour chaque poste (proposition, à valider par l'équipe) :

| Poste | Machine de la ligne | Modèle du catalogue | Correspondance |
|---|---|---|---|
| 1 | Magasin robotisé de composants | M-65, robot mobile de transfert | approchée |
| 2 | Îlot de brasage sélectif | M-31, soudage laser | approchée |
| 3 | Station de vision | M-54, scanner optique 3D | proche |
| 4 | Cobot de vissage | M-64, robot collaboratif | directe |
| 5 | Banc d'étalonnage automatique | M-63, machine d'essais | approchée |
| 6 | Étiqueteuse et conditionneuse | M-17, marquage laser | approchée |

## Campagne de mesure

- **Organisation** : 3 quarts par jour (3x8), donc 3 quarts par poste et par jour.
- **Volume** : 90 quarts par poste, soit environ 30 jours de campagne, répartis entre les trois modèles.
- **Quart de nuit** : le quart de nuit du 24 au 25 octobre 2026 est inclus (changement d'heure, 540 minutes).
- **Données** : agrégées par poste et par quart. Aucun identifiant d'opérateur n'est stocké dans les données métier.

## Organisation

Les fonctions sont désignées par leur rôle, sans nom de personne.

```
Direction générale
│   Directeur général (DG) ── Assistante de direction
│
├── Directeur industriel
│   ├── Responsable de production
│   │   ├── Chef de quart matin (1)  ── 6 opérateurs
│   │   ├── Chef de quart après-midi (1) ── 6 opérateurs
│   │   └── Chef de quart nuit (1)   ── 6 opérateurs
│   ├── Responsable maintenance ── 4 techniciens maintenance
│   ├── Responsable qualité ── 2 techniciens qualité
│   ├── Responsable logistique ── 2 magasiniers
│   └── Ingénieur méthodes ── Responsable amélioration continue
│
├── Directeur commercial ── 2 commerciaux
├── Directeur administratif et financier (DAF) ── Comptable
└── Responsable RH ── Gestionnaire paie
```

| Fonction | Nombre |
|---|---|
| Direction générale (DG, assistante) | 2 |
| Directions (industriel, commercial, DAF, RH) | 4 |
| Production (responsable, chefs de quart) | 4 |
| Opérateurs (3 équipes × 6) | 18 |
| Maintenance (responsable, techniciens) | 5 |
| Qualité (responsable, techniciens) | 3 |
| Méthodes et amélioration continue | 2 |
| Logistique (responsable, magasiniers) | 3 |
| Commercial, comptabilité, paie | 4 |
| **Total** | **45** |

- **Chef de quart** : responsable d'une équipe pendant son quart. Il répartit les opérateurs sur les 6 machines, suit la production, gère les incidents, rédige la passation et encadre les opérateurs. Il ne travaille pas sur une machine.
- Une quatrième équipe de remplacement n'est pas prévue dans cette version.

## Points à trancher par l'équipe

- Temps par machine : validés (accord du gardien produit, issue #21).
- Composants par modèle : à valider par le gardien produit (proposition dans « Composants par modèle »).
- Répartition des volumes entre les trois modèles : égale, validée (issue #21).
- Causes d'arrêt, décidées dans l'issue #21 : `attente_matiere` au poste 1 ; `changement_serie` aux postes 1, 2 et 4 ; `etalonnage` au poste 5. Il n'y a pas de cause `reglage`.
- Machines ajoutées par rapport au spec (magasin robotisé, banc d'étalonnage, étiqueteuse) : à valider par le gardien produit.
