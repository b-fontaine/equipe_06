// Lecture d'un CSV simple : séparateur virgule ou point-virgule (Excel en français).
import '../domain/services/lecteur_csv.dart';

class LecteurCsvTexte implements LecteurCsv {
  // shortcut: pas de séparateur à l'intérieur d'une valeur entre guillemets ; à revoir si
  // une colonne de texte libre (commentaire d'arrêt) est importée un jour.
  @override
  ({Set<String> colonnes, List<LigneCsv> lignes}) lire(String contenu) {
    final lignes = contenu.replaceFirst('﻿', '').split(RegExp(r'\r\n?|\n'));
    final separateur = lignes.first.contains(';') ? ';' : ',';
    List<String> decouper(String ligne) => [
      for (final v in ligne.split(separateur)) v.replaceAll('"', '').trim(),
    ];
    final entete = decouper(lignes.first);
    return (
      colonnes: entete.toSet(),
      lignes: [
        for (var i = 1; i < lignes.length; i++)
          if (lignes[i].trim().isNotEmpty)
            (numero: i + 1, valeurs: _associer(entete, decouper(lignes[i]))),
      ],
    );
  }

  /// Une valeur absente en fin de ligne devient un texte vide.
  static Map<String, String> _associer(
    List<String> entete,
    List<String> valeurs,
  ) => {
    for (var c = 0; c < entete.length; c++)
      entete[c]: c < valeurs.length ? valeurs[c] : '',
  };
}
