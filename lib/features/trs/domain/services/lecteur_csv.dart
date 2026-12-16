// Contrat de lecture d'un fichier CSV de déclarations, sans règle métier.

/// Une ligne du fichier : son numéro (l'en-tête est la ligne 1) et ses valeurs par colonne.
typedef LigneCsv = ({int numero, Map<String, String> valeurs});

abstract interface class LecteurCsv {
  /// Colonnes présentes dans l'en-tête, et lignes non vides.
  ({Set<String> colonnes, List<LigneCsv> lignes}) lire(String contenu);
}
