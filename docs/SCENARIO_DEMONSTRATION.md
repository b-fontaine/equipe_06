# Scénario de démonstration et tests à réaliser

Trame pour la soutenance du 29/01/2027 (thème B, ligne 4). À relire et à adapter par l'équipe.

Source : [dépôt du cours](https://github.com/b-fontaine/master-1-iti-dev), fichiers `cours/projets/themes.md` (thème B), `cours/supports/day-4/01-test-d-acceptation.md` et `cours/supports/day-5/02-la-soutenance-d-equipe.md`.

## Ce que l'énoncé attend

1. Importer le CSV d'un quart de nuit chaotique.
2. Saisir ses arrêts.
3. Afficher le TRS et le Pareto.
4. L'enseignant modifie une durée d'arrêt : le TRS et les pertes changent aussitôt.
5. Montrer que la nuit du 24 au 25 octobre dure 9 heures.

À cinq, les questions individuelles prennent 15 minutes sur 20. Il reste **environ 5 minutes** pour toute la partie commune. Répartition proposée, à corriger après la répétition :

| Temps | Contenu | Qui (proposition) | Remplaçant |
|---|---|---|---|
| 2 min 30 | Démonstration | KyllianProEtu parle, un membre tient le clavier | à choisir |
| 1 min 30 | Sous le capot | Swarty199 et evancomaguennou | à choisir |
| 1 min | Conformité | baptoeuf | à choisir |

## 1. Avant de passer

Sur le poste et dans le navigateur du jour J :

- [ ] Ouvrir <https://b-fontaine.github.io/equipe_06/> en rôle **Responsable**.
- [ ] Cliquer sur **Réinitialiser les données** et confirmer.
- [ ] Avoir `docs/exemples/declarations_nuit_24_octobre.csv` sur le bureau.
- [ ] Choisir le **samedi 24 octobre 2026**, le poste **2 · Brasage**, le quart **Nuit**. L'écran affiche un TRS de 0,0 % : aucune pièce n'est déclarée.
- [ ] Ouvrir à l'avance la PR choisie, les PR `erreur-agent`, la fiche de conformité et la vidéo de secours.

## 2. La démonstration

| # | Geste | Résultat attendu à l'écran | Phrase à dire |
|---|---|---|---|
| 1 | Montrer la ligne « Changement d'heure » | Quart de 22:00 à 06:00, **540 min** | « Cette nuit dure 9 heures, car on change d'heure. L'outil compte la durée réelle. » |
| 2 | **Importer un CSV**, choisir le fichier | 6 lignes importées, 6 rejetées avec leur motif | « Chaque ligne refusée dit pourquoi. » |
| 3 | Fermer le rapport | D 100,0 %, P 69,1 %, Q 92,5 %, **TRS 64,0 %** | « Les pièces sont là, il manque les arrêts. » |
| 4 | **Ajouter un arrêt** : Panne, 23:00, 115 min | D 78,7 %, P 87,8 %, TRS 64,0 % | « Le formulaire rappelle de ne mettre aucun nom. » |
| 5 | **Ajouter un arrêt** : Pause, 04:00, 30 min | D 77,5 %, P 94,5 %, TRS 67,7 % | « La pause est planifiée : elle réduit le temps requis. » |
| 6 | **Ajouter un arrêt** : Changement de série, 05:00, 20 min | D 73,5 %, P 99,6 %, Q 92,5 %, **TRS 67,7 %** | « Marche : 375 minutes sur 510. » |
| 7 | Descendre au **Pareto des arrêts** | Panne 115 min, changement de série 20 min | « On voit où agir en premier : la panne. » |
| 8 | L'enseignant modifie la panne : **150 min** | D 66,7 %, P 100,0 % « Plafonnée à 100 % », **TRS 61,7 %**, panne à 150 min dans le Pareto | « Tout est recalculé aussitôt. » |
| 9 | Passer en rôle **Opérateur**, choisir le poste 2 | Plus de bouton d'import, ni de modification | « L'opérateur déclare, il ne corrige pas. » |

Pour gagner du temps, saisir les arrêts des étapes 4 et 5 avant de passer et ne montrer que l'étape 6. Dans ce cas, l'import affiche directement D 77,5 %, P 94,5 %, TRS 67,7 %.

### Si l'enseignant choisit une autre durée de panne

| Panne | D | P | TRS |
|---|---|---|---|
| 60 min | 84,3 % | 86,8 % | 67,7 % |
| 90 min | 78,4 % | 93,3 % | 67,7 % |
| 115 min (départ) | 73,5 % | 99,6 % | 67,7 % |
| 120 min | 72,5 % | 100,0 % (plafonnée) | 67,1 % |
| 150 min | 66,7 % | 100,0 % (plafonnée) | 61,7 % |
| 180 min | 60,8 % | 100,0 % (plafonnée) | 56,2 % |
| 240 min | 49,0 % | 100,0 % (plafonnée) | 45,3 % |

- **Plus courte que 115 min** : le TRS ne bouge pas. C'est normal : la disponibilité monte, mais les mêmes pièces sont faites en plus de temps, donc la performance baisse d'autant. D et le Pareto changent bien.
- **Plus longue que 360 min** : refusée, car la panne chevaucherait la pause de 04:00.

### En réserve : un cas publié de l'énoncé

À montrer seulement s'il reste du temps, ou si l'enseignant veut comparer avec l'énoncé (cas 2).

1. Avant de passer, après la réinitialisation : **Nouvel OF** `OF-CAS2`, quantité 330, cycle 60 s. Puis, le 6 octobre, dans **Gestion des données**, supprimer la déclaration du poste 1, quart de l'après-midi.
2. Pendant le passage : 6 octobre, poste 1, **Après-midi**, **Déclarer des pièces**, `OF-CAS2`, 330 produites, 33 rebutées.
3. Résultat attendu : **D 86,7 %, P 84,6 %, Q 90,0 %, TRS 66,0 %**.

## 3. Sous le capot et conformité

À choisir en équipe, un seul élément par ligne :

| À montrer | Proposition | Choix de l'équipe |
|---|---|---|
| Une règle du harnais qui a servi | Le test qui interdit `60` et `3600` dans `domain/` | |
| Une décision sur les données | Aucun identifiant d'opérateur dans les données métier | |
| Un moment de l'historique git | Les cas d'acceptation écrits rouges, puis verts | |
| Les mesures | Temps estimé, temps réel, retouches, relevés dans les PR | |
| Deux erreurs réelles de l'agent | Aucune PR n'a encore l'étiquette `erreur-agent` ; ne rien inventer | |
| La conformité | La fiche, la réponse du RSSI, « n'utilisez pas cet outil pour évaluer une personne » | |

## 4. En cas de panne

| Ce qui casse | Ce qu'on fait |
|---|---|
| Les données | **Réinitialiser les données**, puis reprendre à l'étape 2 |
| Le réseau ou le site | L'application lancée sur le poste (`flutter run -d chrome`), prête avant de passer |
| Le poste | Un autre poste, le site publié et le CSV sur une clé USB |
| Tout | La vidéo, commentée à voix haute. Elle ne remplace jamais le direct sans panne |

## 5. Tests à réaliser

### A. Les 8 cas d'acceptation (notés)

La règle obligatoire est notée sur le nombre de cas verts. `test/acceptance/` n'en contient aucun. Le calcul, lui, donne déjà les 8 bons résultats (`test/features/trs/domain/regles/trs_du_quart_test.dart`).

| Cas | Ce qu'il vérifie | TRS attendu | `.feature` écrit | Vert |
|---|---|---|---|---|
| 1 | Aucun arrêt | 92,8 % | [ ] | [ ] |
| 2 | Une pause et deux arrêts | 66,0 % | [ ] | [ ] |
| 3 | Une panne qui dépasse la fin du quart | 83,3 % | [ ] | [ ] |
| 4 | Performance plafonnée | 95,0 % | [ ] | [ ] |
| 5 | Deux ordres de fabrication | 70,0 % | [ ] | [ ] |
| 6 | Quart entièrement planifié | non calculable | [ ] | [ ] |
| 7 | Panne tout le quart, aucune pièce | 0,0 % | [ ] | [ ] |
| 8 | Nuit de 540 minutes | 91,7 % | [ ] | [ ] |

1. Un membre de l'équipe recopie lui-même les cas dans `test/acceptance/calculer_le_trs.feature` (tâche du gardien produit). Un agent n'a pas le droit d'écrire dans ce dossier. Le texte complet est dans le cours : `day-4/01-test-d-acceptation.md`, section 6.3.
2. Un second membre compare chaque ligne au tableau de l'énoncé.
3. On constate que les cas sont rouges, et on garde ce commit.
4. On ajoute les étapes de `test/steps/`, préparées à part et déjà essayées : `+8: All tests passed!`.
5. Le relecteur fausse une valeur sur son poste, constate le rouge, puis annule.

### B. Écart avec l'énoncé, corrigé le 23/12

L'énoncé (règle 6) dit : sans temps de marche ou sans pièce produite, le TRS vaut **0**. Seul un temps requis nul donne « non calculable ». L'écran **Disponibilité du quart** affichait « non calculable » dans les trois cas : il suit maintenant l'énoncé, comme l'accueil.

Quatre tests attendaient l'ancienne règle. Ils ont été corrigés parce que l'énoncé dit autre chose, pas pour les faire passer.

### C. Tests à la main avant la soutenance

| # | Test | Résultat attendu | Date, navigateur | OK |
|---|---|---|---|---|
| 1 | Jouer les étapes 1 à 9 sur le poste du jour J | Les chiffres du tableau | | [ ] |
| 2 | Réinitialiser, puis rejouer | Les mêmes chiffres | | [ ] |
| 3 | Importer le CSV une deuxième fois | 0 ligne importée | | [ ] |
| 4 | Importer un fichier sans la colonne `poste` | Fichier refusé, `colonnes_manquantes` | | [ ] |
| 5 | Ajouter un arrêt qui en chevauche un autre | Refus expliqué | | [ ] |
| 6 | Le 7 octobre, poste 1, Matin | TRS non calculable, sans erreur | | [ ] |
| 7 | En opérateur, chercher l'import et la correction | Absents | | [ ] |
| 8 | Exporter les TRS, ouvrir le fichier dans un tableur | Colonnes lisibles, « n.c. » pour le 7 octobre | | [ ] |
| 9 | Créer un quart, le retrouver, le supprimer | Le quart apparaît puis disparaît | | [ ] |
| 10 | Projeter l'application | Le texte se lit du fond de la salle | | [ ] |
| 11 | Couper le réseau, passer au secours | Reprise par la voie prévue | | [ ] |
| 12 | Suivre le README sur un poste neuf | Moins de 10 minutes | | [ ] |

### D. Tests automatiques

Ajoutés avec cette trame :

- [x] Ce scénario : import, trois arrêts, TRS 67,7 %, puis panne à 150 min et TRS 61,7 %.
- [x] Fichier CSV de plus de 200 Ko refusé (limite de l'énoncé).
- [x] Les étapes 3 à 9 jouées à l'écran, avec les boutons et les formulaires. Ce test a trouvé un blocage, corrigé : l'opérateur ne pouvait pas choisir le poste déjà affiché.
- [x] Une panne de 361 min refusée, car elle chevauche la pause.
- [x] L'écran **Disponibilité du quart** affiche 0 sans pièce produite.
- [x] Une mini base réaliste sur deux mois : 738 quarts comparés à des résultats calculés à part, dont la nuit de 7 heures du passage à l'heure d'été ([`test/donnees/`](../test/donnees/README.md)).

## 6. Répétition

| Date | Démonstration | Sous le capot | Conformité | Total | À corriger |
|---|---|---|---|---|---|
| | | | | | |

## Ce qui a été vérifié

Le 22/12/2026, les étapes 1 à 8 ont été jouées sur le site publié : import, trois arrêts, panne portée à 150 min et Pareto. Les chiffres des tableaux et du cas 2 ont été calculés avec le code de l'application. Le 23/12/2026, les étapes 3 à 9 passent aussi dans un test automatique de l'écran. L'étape 9 a été rejouée le même jour sur le site publié, à la date du 6 octobre : l'opérateur choisit le poste 2, sans bouton d'import. Le premier affichage du site a pris plus de 10 secondes : l'ouvrir avant de passer. Pas essayé à l'écran : le cas 2, les tests de la partie C et le secours. Aucune durée n'a été chronométrée.
