/// Détecteur des littéraux de conversion `60` et `3600` (thème B).
///
/// Principe : on retire d'abord les commentaires et les chaînes (où ces
/// nombres sont légitimes), puis on cherche les nombres isolés 60 ou 3600,
/// avec ou sans partie décimale nulle (`60.0`).
/// Limites : chaînes triples (`'''`) et séparateurs `_` non gérés.
library;

// Une alternative par type de zone à ignorer : commentaire bloc, commentaire
// de ligne, chaîne simple ou double (avec échappements).
final _zonesIgnorees = RegExp(
  r'/\*[\s\S]*?\*/|//[^\n]*|'
  r"'(?:\\.|[^'\\\n])*'|"
  r'"(?:\\.|[^"\\\n])*"',
);

// 60 ou 3600 non collé à un autre chiffre, une lettre, `_` ou un point.
final _litteral = RegExp(r'(?<![\w.])(60|3600)(?:\.0+)?(?![\w.])');

/// Renvoie les littéraux interdits (60 ou 3600) trouvés dans [source],
/// dans l'ordre d'apparition.
List<int> litterauxInterdits(String source) {
  final code = source.replaceAll(_zonesIgnorees, ' ');
  return [for (final m in _litteral.allMatches(code)) int.parse(m.group(1)!)];
}
