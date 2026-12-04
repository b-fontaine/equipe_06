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
| CT-12 | jusqu'à 120 °C | à définir | à définir |
| CT-15 | jusqu'à 150 °C | à définir | à définir |
| CT-20 | jusqu'à 200 °C | à définir | à définir |

Passer d'un modèle à l'autre demande de changer les composants aux postes 1 (approvisionnement) et 2 (brasage) : ces arrêts relèvent de la catégorie `changement_serie`.

## La ligne 4

Une ligne, six postes, six machines automatiques. Chaque machine est surveillée par un opérateur (6 opérateurs au total). Le poste de conditionnement est le dernier de la ligne.

| n° | Poste | Machine | Rôle de l'opérateur | Temps de cycle idéal |
|---|---|---|---|---|
| 1 | Approvisionnement | Magasin robotisé de composants | recharge les bobines et bacs | à définir |
| 2 | Brasage | Îlot de brasage sélectif | change la pâte, surveille le programme | à définir |
| 3 | Contrôle visuel | Station de vision | traite les pièces rejetées | à définir |
| 4 | Vissage | Cobot de vissage | alimente en boîtiers et vis | à définir |
| 5 | Étalonnage et test | Banc d'étalonnage automatique | valide les écarts de mesure | à définir |
| 6 | Conditionnement | Étiqueteuse et conditionneuse automatique | contrôle les étiquettes et les cartons | à définir |

Les temps de cycle idéaux sont en secondes (suffixe `S` dans le code). Ils restent à fixer par l'équipe, dans la fourchette du spec (20 à 60 s pour le produit entier).

## Étapes de fabrication (commun aux trois modèles)

1. Approvisionnement des composants par le magasin robotisé.
2. Brasage sélectif des composants traversants.
3. Contrôle visuel après brasage.
4. Vissage du boîtier et du capteur sur la carte.
5. Étalonnage et test fonctionnel du capteur.
6. Conditionnement et étiquetage.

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

- Temps de cycle idéal de chaque poste, pour chacun des trois modèles.
- Composants propres à chaque modèle (les noms actuels sont génériques).
- Répartition des volumes entre les trois modèles (égale par défaut).
- Liste des causes d'arrêt par machine (par exemple `attente_matiere` au poste 1, `changement_serie` aux postes 2 et 4).
- Validation des machines ajoutées par rapport au spec (magasin robotisé, banc d'étalonnage, étiqueteuse).
