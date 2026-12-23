# Mini base de l'atelier d'essai

Un second jeu de données, réaliste mais **inventé**, distinct de la campagne de démonstration. Il sert aux tests, et le responsable peut le consulter dans l'application (bouton « Base de données »), sans le modifier. Il n'entre pas dans le tableau de bord. Aucune donnée ne vient d'une vraie usine : le cours l'interdit dans le dépôt.

`test/features/trs/data/atelier_test.dart` le saisit dans une vraie base SQLite avec les cas d'usage de l'application, la ferme, la rouvre et compare les résultats.

**Pour voir la base** : lancer `flutter test test/features/trs/data/atelier_test.dart`, puis ouvrir `build/atelier_essai.sqlite` avec un outil SQLite (par exemple DB Browser for SQLite). Ce fichier est recréé à chaque test et n'est pas versionné.

## Contenu

Deux mois d'activité, du 2 février au 28 mars 2026 : 6 postes, 3 quarts par jour ouvré.

| Fichier (`atelier/`) | Lignes | Contenu |
|---|---|---|
| `postes.csv` | 6 | Les postes et leurs machines |
| `ordres.csv` | 26 | Les ordres de fabrication et leur temps de cycle |
| `quarts.csv` | 123 | Les horaires, en UTC (738 quarts pour les 6 postes) |
| `arrets.csv` | 2 584 | Heures, catégorie, cause et ticket |
| `declarations.csv` | 837 | Pièces, au format d'import de l'application |
| `trs_attendus.csv` | 738 | Résultats de chaque quart, au format d'export de l'application |
| `pertes_attendues.csv` | 4 | Minutes perdues par cause |

## Situations d'atelier couvertes

| Situation | Exemple (poste, début du quart en UTC) | TRS |
|---|---|---|
| Panne à cheval sur deux quarts (6 fois) | P2, 11/02 13:00 et 21:00 | 69,7 % et 69,4 % |
| Déclaration oubliée (5 fois) | P3, 06/02 05:00 | 0,0 % |
| Machine en panne tout le quart (2 fois) | P1, 23/02 21:00 | 0,0 % |
| Maintenance pendant tout le quart (2 fois) | P6, 16/02 13:00 | non calculable |
| Cadence au-dessus de l'idéal, performance plafonnée (4 fois) | P3, 05/03 21:00 | 90,7 % |
| Nuit du passage à l'heure d'été, 7 heures | tous, 28/03 21:00 | |

S'y ajoutent les changements de modèle en cours de quart (deux OF), l'étalonnage du lundi au poste 5, et 19 lignes de panne sans ticket.

## D'où viennent les résultats attendus

`generer_atelier.py` invente les données (tirage à graine fixe) et calcule les TRS en fractions exactes, **sans utiliser le code de l'application**. Le relancer redonne les mêmes fichiers : `python test/donnees/generer_atelier.py`.

**Ne jamais remplacer `trs_attendus.csv` par un export de l'application** : le test se comparerait à lui-même.

Une ligne à vérifier à la main, P4 le 3 février à 05:00 UTC :

- requis : 480 − 30 (pause) = 450 min ;
- marche : 450 − 4 − 2 − 5 (petits arrêts) = 439 min, donc D = 439 ÷ 450 = 97,6 % ;
- 1 000 pièces à 25 s, soit 25 000 s sur 26 340 s de marche : P = 94,9 % ;
- 4 rebuts : Q = 996 ÷ 1 000 = 99,6 % ;
- TRS = 24 900 s utiles et bonnes ÷ 27 000 s requises = 92,2 %.
