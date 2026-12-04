# Projet d'équipe (Flutter, Clean Architecture)

## Contexte
- Projet d'enseignement (Master ITI, Nantes Université, 2026-2027) : un outil à courte durée de vie répondant à un besoin ponctuel, par équipe de 3 à 5 étudiants qui débutent en code. Notre thème : B, le TRS de la ligne 4 (voir `PROJET.md`).
- Tout est fictif : aucune donnée réelle, aucun secret, aucune donnée personnelle (le dépôt et le build web sont publics).
- Pile commune : Flutter (Dart), Clean Architecture, get_it, flutter_bloc, TDD + BDD (`bdd_widget_test`), SQLite via drift.
- Socle obligatoire : modèle relationnel (4 entités liées au moins) avec migrations, règle métier testée, jeu de données reproductible, import CSV, tests + CI avec publication GitHub Pages, sécurité, fiche de conformité (`docs/fiche_conformite.md`). Tableau de bord et export : souhaitables.
- Calendrier : séance 4 le 16/12/2026, travail d'équipe jusqu'au 27/01/2027, soutenance le 29/01/2027 après-midi (démonstration, explication technique, questions individuelles).
- Évaluation : chaque étudiant doit pouvoir expliquer ce qu'il a produit ou validé ; l'assistant exécute sous le contrôle de l'étudiant. Dans les explications, définir les termes techniques simplement.

## Commandes
- Installer : `flutter pub get`
- Générer le code : `dart run build_runner build --delete-conflicting-outputs`
- Tests : `flutter test` · Analyse : `flutter analyze` · Format : `dart format .`
- Lancer : `flutter run -d chrome`
- Migrations de la base : `dart run drift_dev make-migrations`

## Règles
- Une fonctionnalité = un dossier `lib/features/<nom>/`, avec `domain/`, `data/`, `presentation/` ; ce qui est commun va dans `lib/core/`.
- `domain/` n'importe jamais `data/` ni `presentation/`, ni Flutter.
- Un Cubit ou un BLoC ne reçoit que des cas d'usage, jamais un repository (sinon la garde `RequireRole` est contournée).
- Interface : importer `package:material_ui/material_ui.dart` ; `package:flutter/material.dart` est interdit (déprécié, `flutter analyze` échoue).
- Les tests suivent la même arborescence sous `test/` ; scénarios `.feature` dans `test/scenarios/`, étapes dans `test/steps/`.
- Test d'abord : un test qui échoue, puis le code minimal qui le fait passer.
- Voir `docs/ARCHITECTURE.md` avant de créer un fichier ; la feature `lib/features/jets/` sert d'exemple.
- Toute modification d'une table drift = `schemaVersion` + 1 et la procédure de `docs/ARCHITECTURE.md` (section 7, migrations).

## Interdits
- Ne jamais modifier, désactiver ni supprimer un test pour le faire passer.
- Ne jamais modifier `test/acceptance/`.
- Ne jamais modifier à la main `drift_schemas/` ni les fichiers `*.steps.dart`.
- Ne jamais supprimer ni régénérer un instantané `drift_schemas/**/drift_schema_v*.json` déjà fusionné dans `main`, même si le message d'erreur de `drift_dev` le propose (« delete the existing schema file ») : passer `schemaVersion` à la version suivante. La CI refuse la PR sinon.
- Aucune donnée réelle, aucun secret, aucun nom de personne dans le dépôt.

## Avant de dire « c'est terminé »
Lancer les commandes de vérification du `README.md` (« Vérifier avant une PR »), dont `dart format .` (la CI contrôle la mise en forme), `flutter analyze` et `flutter test`, et coller le résultat.
