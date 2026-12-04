/// Conversions d'unités du projet (thème B, TRS de la ligne 4).
///
/// Convention : les durées sont en minutes entières (suffixe `Min`), les temps
/// de cycle idéaux en secondes (suffixe `S`). Toute conversion passe par ce
/// fichier : la couche `domain/` ne contient jamais de littéral de conversion.
library;

/// Nombre de secondes dans une minute.
const int secondesParMinute = 60;

/// Convertit une durée en minutes entières en secondes, sans perte (entiers).
int secondesDepuisMinutes(int minutes) => minutes * secondesParMinute;
