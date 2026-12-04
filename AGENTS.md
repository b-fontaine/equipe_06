# Projet d'équipe (Flutter, Clean Architecture)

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

## Thème B — TRS de la ligne 4
- Exprimer les durées en minutes entières avec le suffixe `Min` ou les représenter par le type `Duration`, sans introduire d'arrondi intermédiaire dans les calculs du TRS.
- Exprimer les temps de cycle idéaux en secondes et suffixer les identifiants correspondants par `S`.
- Centraliser les conversions d'unités dans `lib/core/unites.dart`. Les littéraux `60` et `3600` sont interdits dans les sources de la couche `domain/`, conformément au futur test d'architecture demandé par le professeur.
- Calculer le TRS et ses composantes avec une arithmétique exacte, sans `double`.
- Arrondir uniquement à l’affichage, au dixième de point de pourcentage (0,1 point), avec les demis arrondis vers le haut.
- Calculer les durées réelles à partir des horodatages UTC de début et de fin.
- Respecter les périmètres définis dans la section « Rôles dans l’équipe » de `PROJET.md`.
- Ne jamais modifier directement la branche `main`.

## Journal
- À chaque PR, ajouter une ligne à la fin de `JOURNAL.md` : `AAAA-MM-JJ HH:MM:SS — <identifiant GitHub> — <demande résumée> — <ce qui a été fait ou décidé>`.
- Ne consigner que ce qui s'est passé. Pas d'état courant, pas de tâche à venir : ça se trouve dans `PROJET.md` ou dans les issues.
- Prendre l'heure réelle au moment de l'écriture (`date`), jamais une heure inventée.
- Ne pas recopier un texte collé en entier, ni une donnée personnelle.
- La CI refuse une PR qui ne modifie pas `JOURNAL.md`.

## Avant de dire « c'est terminé »
Lancer les commandes de vérification du `README.md` (« Vérifier avant une PR »), dont `dart format .` (la CI contrôle la mise en forme), `flutter analyze` et `flutter test`, et coller le résultat.
