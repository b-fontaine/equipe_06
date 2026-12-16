/// Domaines tiers tolérés dans web/. Vide par défaut : le site ne charge rien
/// depuis Internet (voir README, « CanvasKit et Internet »). Toute exception
/// demande l'accord de l'équipe et une ligne dans docs/fiche_conformite.md.
const domainesAutorises = <String>{};

// Une adresse absolue ou « sans protocole » (//hote/...), jusqu'au premier
// caractère qui ne peut pas faire partie du nom de domaine.
const _hote = r'(?:https?:)?//([A-Za-z0-9.-]+)';

// Les motifs ci-dessous visent les CHARGEMENTS, pas les liens de navigation :
// <a href> est volontairement ignoré (l'utilisateur choisit de le suivre).
final _motifs = <RegExp>[
  // src= sur n'importe quelle balise (script, img, iframe, source, ...).
  RegExp('\\ssrc\\s*=\\s*["\']?$_hote'),
  // href= sur <link> uniquement : feuilles de style, polices, preconnect.
  RegExp('<link\\b[^>]*?\\shref\\s*=\\s*["\']?$_hote'),
  // @import et url(...) dans du CSS ou un attribut style.
  RegExp('@import\\s+(?:url\\()?\\s*["\']?$_hote'),
  RegExp('url\\(\\s*["\']?$_hote'),
  // JavaScript : s.src = '...', fetch('...'), import('...').
  RegExp('\\.src\\s*=\\s*["\'`]$_hote'),
  RegExp('\\bfetch\\(\\s*["\'`]$_hote'),
  RegExp('\\bimport\\(\\s*["\'`]$_hote'),
];

/// Noms de domaine chargés depuis l'extérieur par [source] (HTML, CSS ou JS),
/// dans l'ordre d'apparition, hors [autorises].
List<String> domainesExternes(
  String source, {
  Set<String> autorises = const {},
}) {
  // Clé = fin du motif, donc du nom de domaine (dernier groupe) : deux motifs qui voient la même adresse
  // (@import url("...")) ne la comptent qu'une fois.
  final trouves = <int, String>{};
  for (final motif in _motifs) {
    for (final m in motif.allMatches(source)) {
      final hote = m.group(1)!.toLowerCase();
      if (!autorises.contains(hote)) trouves[m.end] = hote;
    }
  }
  final positions = trouves.keys.toList()..sort();
  return [for (final p in positions) trouves[p]!];
}
