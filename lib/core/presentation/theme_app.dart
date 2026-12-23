// Thème de l'application, clair et sombre, d'après la fiche de style (palette, arrondis, boutons).
import 'package:material_ui/material_ui.dart';

import 'verre.dart';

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
  carte: const Color(0xA6FFFFFF),
  dialogue: const Color(0xFFF7F8FC),
  reflet: const Color(0xFFFFFFFF),
  ombre: const Color(0x1A2B3A67),
  texte: const Color(0xFF1D1D1F),
  secondaire: const Color(0xFF5A5D68),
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
  carte: const Color(0x12FFFFFF),
  dialogue: const Color(0xFF1B2131),
  reflet: const Color(0x66FFFFFF),
  ombre: const Color(0x59000000),
  texte: const Color(0xFFF5F5F7),
  secondaire: const Color(0xFFA6A9B6),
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
  required Color dialogue,
  required Color reflet,
  required Color ombre,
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
  BordVerre verre(double rayon) =>
      BordVerre(borderRadius: .circular(rayon), reflet: reflet, ombre: ombre);
  // Pastilles et boutons : une pellicule de la couleur du texte, plus dense au survol.
  final pellicule = texte.withValues(alpha: 0.07);
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: 'Inter',
    colorScheme: schema,
    // Menus déroulants et dessous des pastilles.
    canvasColor: dialogue,
    // Le fond est dessiné une fois pour toutes les pages (FondAmbiance).
    scaffoldBackgroundColor: const Color(0x00000000),
    pageTransitionsTheme: PageTransitionsTheme(
      builders: {
        for (final p in TargetPlatform.values) p: const TransitionFondu(),
      },
    ),
    extensions: [sens],
    // Carte : plaque de verre translucide, bord lumineux.
    cardTheme: CardThemeData(
      color: carte,
      elevation: 0,
      surfaceTintColor: const Color(0x00000000),
      margin: EdgeInsets.zero,
      shape: verre(28),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: dialogue,
      surfaceTintColor: const Color(0x00000000),
      shape: verre(28),
    ),
    chipTheme: ChipThemeData(
      showCheckmark: false,
      color: WidgetStateProperty.resolveWith(
        (etats) => etats.contains(WidgetState.selected) ? accent : pellicule,
      ),
      labelStyle: TextStyle(
        fontFamily: 'Inter',
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: texte,
      ),
      secondaryLabelStyle: TextStyle(
        fontFamily: 'Inter',
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: surAccent,
      ),
      side: BorderSide.none,
      shape: const StadiumBorder(),
      padding: const .symmetric(horizontal: 8, vertical: 8),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        backgroundColor: pellicule,
        foregroundColor: texte,
        selectedBackgroundColor: accent,
        selectedForegroundColor: surAccent,
        side: BorderSide.none,
        padding: const .symmetric(horizontal: 14),
      ),
      selectedIcon: const SizedBox.shrink(),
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
        padding: const .symmetric(horizontal: 20),
        side: BorderSide.none,
        backgroundColor: pellicule,
        foregroundColor: texte,
      ),
    ),
    // Barre du haut transparente : la page y pose une capsule de verre (BarreVerre).
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0x00000000),
      toolbarHeight: 72,
      titleSpacing: 32,
      actionsPadding: .only(right: 20),
      surfaceTintColor: Color(0x00000000),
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
