# Atelier d'essai

Un second jeu de données, réaliste mais **inventé**, distinct de la campagne de démonstration. Il sert aux tests, l'application ne le charge jamais. Aucune donnée ne vient d'une vraie usine : le cours l'interdit dans le dépôt.

Les tests le saisissent dans une vraie base SQLite sur disque, avec les cas d'usage de l'application, la ferment, la rouvrent et comparent les résultats (`test/features/trs/data/atelier_test.dart`).

| Fichier (`atelier/`) | Contenu |
|---|---|
| `arrets.csv` | 105 arrêts : heures UTC, catégorie, cause, ticket |
| `declarations.csv` | 44 déclarations, au format d'import de l'application |
| `trs_attendus.csv` | Les résultats des 36 quarts, au format d'export de l'application |

Période : 6 postes, 6 quarts de 8 heures à partir du 17/11/2026 à 06:00 (Paris). Trois OF : `OF-2611-01` (25 s), `OF-2611-02` (32 s), `OF-2611-03` (40 s).

## Situations d'atelier couvertes

| Poste, début du quart (UTC) | Situation | TRS |
|---|---|---|
| P4, 17/11 13:00 et 21:00 | Une panne commence dans un quart et finit dans le suivant | 78,9 % et 75,9 % |
| Tous, 17/11 13:00 et 18/11 13:00 | Changement de modèle en cours de quart : deux OF, et un arrêt de série aux postes 1, 2 et 4 (P1, en panne le 18, ne produit rien) | |
| P6, 17/11 05:00 | Cadence au-dessus de l'idéal : performance plafonnée | 98,1 % |
| P5, 18/11 05:00 | Étalonnage planifié | 80,4 % |
| P1, 18/11 13:00 | En panne tout le quart | 0,0 % |
| P3, 18/11 21:00 | Déclaration oubliée | 0,0 % |
| P6, 18/11 21:00 | Révision tout le quart | non calculable |

## D'où viennent les résultats attendus

`trs_attendus.csv` a été calculé par un script Python séparé, en fractions exactes, sans utiliser le code de l'application. **Ne jamais le remplacer par un export de l'application** : le test se comparerait à lui-même.

Vérifier une ligne à la main, par exemple P1, 17/11 05:00 UTC :

- requis : 480 − 30 (pause) = 450 min ; marche : 450 − 3 − 6 − 19 = 422 min ; D = 422 / 450 = 93,8 % ;
- pièces : voir `declarations.csv` ; P = pièces × 25 s ÷ (422 × 60 s) = 82,9 % ; Q = bonnes ÷ produites = 99,5 % ;
- TRS = 77,4 %.
