// Contrat de lecture de la base d'essai : deux mois d'atelier inventés, en lecture seule.

enum TableEssai { trs, arrets, declarations, ordres, postes }

abstract interface class BaseEssai {
  /// Le contenu CSV de la table.
  Future<String> lire(TableEssai table);
}
