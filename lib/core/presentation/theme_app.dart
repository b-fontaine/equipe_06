// Thème de l'application, clair et sombre, d'après la fiche de style (palette, arrondis, boutons).
import 'package:material_ui/material_ui.dart';

/// Couleurs de sens que le thème de base ne prévoit pas : réussite et alerte.
///
/// Les teintes du thème clair sont plus foncées que celles de la fiche (`#30D158`,
/// `#FF375F`) : celles de la fiche ne tiennent pas le contraste de 4,5:1 sur fond blanc.
class CouleursSens extends ThemeExtension<CouleursSens> {
  const CouleursSens({required this.succes, required this.alerte});

  final Color succes;
  final Color alerte;

  @override
  CouleursSens copyWith({Color? succes, Color? alerte}) => CouleursSens(
    succes: succes ?? this.succes,
    alerte: alerte ?? this.alerte,
  );

  @override
  CouleursSens lerp(CouleursSens? other, double t) => other == null
      ? this
      : CouleursSens(
          succes: Color.lerp(succes, other.succes, t)!,
          alerte: Color.lerp(alerte, other.alerte, t)!,
        );
}

ThemeData themeClair() => _theme(
  luminosite: Brightness.light,
  fond: const Color(0xFFF5F5F7),
  carte: const Color(0xFFFFFFFF),
  texte: const Color(0xFF1D1D1F),
  secondaire: const Color(0xFF6E6E73),
  accent: const Color(0xFF5B5BF0),
  surAccent: const Color(0xFFFFFFFF),
  sens: const CouleursSens(
    succes: Color(0xFF17722F),
    alerte: Color(0xFFC8102E),
  ),
);

ThemeData themeSombre() => _theme(
  luminosite: Brightness.dark,
  fond: const Color(0xFF0B0B0F),
  carte: const Color(0xFF16161C),
  texte: const Color(0xFFF5F5F7),
  secondaire: const Color(0xFF8E8E96),
  accent: const Color(0xFF7C7CFF),
  surAccent: const Color(0xFF0B0B0F),
  sens: const CouleursSens(
    succes: Color(0xFF32D74B),
    alerte: Color(0xFFFF6482),
  ),
);

ThemeData _theme({
  required Brightness luminosite,
  required Color fond,
  required Color carte,
  required Color texte,
  required Color secondaire,
  required Color accent,
  required Color surAccent,
  required CouleursSens sens,
}) {
  final schema = ColorScheme.fromSeed(seedColor: accent, brightness: luminosite)
      .copyWith(
        primary: accent,
        onPrimary: surAccent,
        surface: fond,
        onSurface: texte,
        onSurfaceVariant: secondaire,
        outline: secondaire,
        outlineVariant: texte.withValues(alpha: 0.12),
      );
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: 'Inter',
    colorScheme: schema,
    scaffoldBackgroundColor: fond,
    extensions: [sens],
    // Carte : coins de 16 px, liseré fin et ombre très douce (fiche, sections 2 et 4).
    cardTheme: CardThemeData(
      color: carte,
      elevation: 3,
      shadowColor: const Color(0xFF000000).withValues(alpha: 0.08),
      surfaceTintColor: const Color(0x00000000),
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: .circular(16),
        side: BorderSide(color: schema.outlineVariant),
      ),
    ),
    // Boutons en pilule, assez hauts pour tenir la cible tactile de 48 px.
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: const StadiumBorder(),
        minimumSize: const Size(0, 48),
        padding: const .symmetric(horizontal: 28),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: const StadiumBorder(),
        minimumSize: const Size(0, 48),
        padding: const .symmetric(horizontal: 28),
        side: BorderSide(color: secondaire.withValues(alpha: 0.4)),
      ),
    ),
    // Barre du haut translucide : la page l'habille d'un flou (verre dépoli).
    appBarTheme: AppBarTheme(
      backgroundColor: fond.withValues(alpha: 0.8),
      surfaceTintColor: const Color(0x00000000),
      scrolledUnderElevation: 0,
      elevation: 0,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: .circular(14)),
    ),
  );
  final textes = base.textTheme.apply(bodyColor: texte, displayColor: texte);
  return base.copyWith(
    textTheme: textes.copyWith(
      // Titres plus gras et légèrement serrés ; chiffres de même largeur pour l'alignement.
      headlineSmall: textes.headlineSmall?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: -0.4,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      titleLarge: textes.titleLarge?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: -0.4,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      titleMedium: textes.titleMedium?.copyWith(fontWeight: FontWeight.w600),
    ),
  );
}
