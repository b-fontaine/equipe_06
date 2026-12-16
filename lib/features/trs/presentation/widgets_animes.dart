// Widgets animés des vues TRS : compteur, anneau, frise d'un quart, Pareto, barre de progression.
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'modeles_vue.dart';

/// Couleurs de sens du TRS : D, P, Q gardent la même teinte dans toutes les vues.
class CouleursTrs {
  const CouleursTrs._(
    this.oee,
    this.d,
    this.p,
    this.q,
    this.marche,
    this.panne,
  );

  final Color oee, d, p, q, marche, panne;

  /// Vert et rouge sont réservés aux états de la machine ; la qualité est turquoise.
  static CouleursTrs de(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const CouleursTrs._(
          Color(0xFF7C7CFF),
          Color(0xFF409CFF),
          Color(0xFFFFB340),
          Color(0xFF2DD4BF),
          Color(0xFF32D74B),
          Color(0xFFFF6482),
        )
      : const CouleursTrs._(
          Color(0xFF5B5BF0),
          Color(0xFF0A84FF),
          Color(0xFFFF9F0A),
          Color(0xFF14B8A6),
          Color(0xFF17722F),
          Color(0xFFC8102E),
        );
}

/// Pourcentage en dixièmes de point -> `86,7 %`, ou « non calculable ».
String formaterPourcent(int? dixiemes) => dixiemes == null
    ? 'non calculable'
    : '${dixiemes ~/ 10},${dixiemes % 10} %';

Duration _duree(BuildContext context, int ms) =>
    MediaQuery.disableAnimationsOf(context)
    ? Duration.zero
    : Duration(milliseconds: ms);

/// Pourcentage qui monte de 0 jusqu'à sa valeur.
class CompteurPourcent extends StatelessWidget {
  const CompteurPourcent({super.key, required this.dixiemes, this.style});

  final int? dixiemes;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final cible = dixiemes;
    final texte = style ?? Theme.of(context).textTheme.displaySmall;
    if (cible == null) return Text(formaterPourcent(null), style: texte);
    return TweenAnimationBuilder<double>(
      key: ValueKey(cible),
      tween: Tween(begin: 0, end: cible.toDouble()),
      duration: _duree(context, 900),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => Text(
        formaterPourcent(v.round()),
        style: texte?.copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

/// Anneau qui se remplit ; `dixiemes == null` dessine un anneau vide en pointillé.
class AnneauAnime extends StatelessWidget {
  const AnneauAnime({
    super.key,
    required this.dixiemes,
    required this.couleur,
    this.taille = 200,
    this.epaisseur = 16,
    this.child,
  });

  final int? dixiemes;
  final Color couleur;
  final double taille, epaisseur;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final piste = Theme.of(context).colorScheme.outlineVariant;
    return TweenAnimationBuilder<double>(
      key: ValueKey(dixiemes),
      tween: Tween(begin: 0, end: (dixiemes ?? 0) / 1000),
      duration: _duree(context, 1000),
      curve: Curves.easeOutCubic,
      builder: (context, t, enfant) => SizedBox.square(
        dimension: taille,
        child: CustomPaint(
          painter: _AnneauPainter(t, couleur, piste, epaisseur),
          child: Center(child: enfant),
        ),
      ),
      child: child,
    );
  }
}

class _AnneauPainter extends CustomPainter {
  _AnneauPainter(this.t, this.couleur, this.piste, this.epaisseur);
  final double t, epaisseur;
  final Color couleur, piste;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final zone = rect.deflate(epaisseur / 2);
    final pinceau = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = epaisseur
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(zone, 0, math.pi * 2, false, pinceau..color = piste);
    if (t > 0) {
      canvas.drawArc(
        zone,
        -math.pi / 2,
        math.pi * 2 * t,
        false,
        pinceau..color = couleur,
      );
    }
  }

  @override
  bool shouldRepaint(_AnneauPainter old) =>
      old.t != t || old.couleur != couleur || old.piste != piste;
}

/// Barre de progression arrondie qui se remplit.
class BarreAnimee extends StatelessWidget {
  const BarreAnimee({
    super.key,
    required this.fraction,
    required this.couleur,
    this.hauteur = 12,
  });

  final double fraction;
  final Color couleur;
  final double hauteur;

  @override
  Widget build(BuildContext context) {
    final piste = Theme.of(context).colorScheme.outlineVariant;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: fraction.clamp(0, 1)),
      duration: _duree(context, 800),
      curve: Curves.easeOutCubic,
      builder: (context, t, _) => ClipRRect(
        borderRadius: BorderRadius.circular(hauteur),
        child: Stack(
          children: [
            Container(height: hauteur, color: piste),
            FractionallySizedBox(
              widthFactor: t,
              child: Container(height: hauteur, color: couleur),
            ),
          ],
        ),
      ),
    );
  }
}

String libelleEtat(EtatPlage e) => switch (e) {
  EtatPlage.marche => 'Marche',
  EtatPlage.pause => 'Pause',
  EtatPlage.panne => 'Panne',
  EtatPlage.changementDeSerie => 'Changement de série',
  EtatPlage.maintenance => 'Maintenance préventive',
  EtatPlage.etalonnage => 'Étalonnage',
  EtatPlage.attenteMatiere => 'Attente matière',
  EtatPlage.microArret => 'Micro-arrêt',
};

IconData iconeEtat(EtatPlage e) => switch (e) {
  EtatPlage.marche => Icons.play_arrow_rounded,
  EtatPlage.pause => Icons.pause_rounded,
  EtatPlage.panne => Icons.warning_amber_rounded,
  EtatPlage.changementDeSerie => Icons.swap_horiz_rounded,
  EtatPlage.maintenance => Icons.build_rounded,
  EtatPlage.etalonnage => Icons.straighten_rounded,
  EtatPlage.attenteMatiere => Icons.hourglass_bottom_rounded,
  EtatPlage.microArret => Icons.timer_outlined,
};

Color couleurEtat(BuildContext context, EtatPlage e) {
  final c = CouleursTrs.de(context);
  final neutre = Theme.of(context).colorScheme.onSurfaceVariant;
  return switch (e) {
    EtatPlage.marche => c.marche,
    EtatPlage.panne => c.panne,
    EtatPlage.pause => neutre.withValues(alpha: 0.45),
    EtatPlage.changementDeSerie => c.p,
    EtatPlage.maintenance => neutre.withValues(alpha: 0.75),
    EtatPlage.etalonnage => neutre.withValues(alpha: 0.6),
    EtatPlage.attenteMatiere => const Color(0xFFB7791F),
    EtatPlage.microArret => const Color(0xFF8B5CF6),
  };
}

/// Frise horizontale d'un quart : une plage par état, qui se déroule de gauche à droite.
class FriseQuart extends StatelessWidget {
  const FriseQuart({super.key, required this.plages});

  final List<PlageDuQuart> plages;

  @override
  Widget build(BuildContext context) {
    final etats = {for (final p in plages) p.etat};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TweenAnimationBuilder<double>(
          key: ValueKey(plages),
          tween: Tween(begin: 0, end: 1),
          duration: _duree(context, 1100),
          curve: Curves.easeOutCubic,
          builder: (context, t, _) => ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Align(
              alignment: Alignment.centerLeft,
              widthFactor: 1,
              child: SizedBox(
                height: 44,
                child: Stack(
                  children: [
                    Row(
                      children: [
                        for (final p in plages)
                          Expanded(
                            flex: p.minutes,
                            child: Tooltip(
                              message:
                                  '${libelleEtat(p.etat)} : ${p.minutes} min',
                              child: Container(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 1,
                                ),
                                color: couleurEtat(context, p.etat),
                                alignment: Alignment.center,
                                child: p.minutes >= 40
                                    ? Text(
                                        '${p.minutes}',
                                        style: const TextStyle(
                                          color: Color(0xFFFFFFFF),
                                          fontWeight: FontWeight.w600,
                                          fontSize: 12,
                                        ),
                                      )
                                    : null,
                              ),
                            ),
                          ),
                      ],
                    ),
                    // Rideau qui se retire : révèle la frise de gauche à droite.
                    Positioned.fill(
                      child: FractionallySizedBox(
                        alignment: Alignment.centerRight,
                        widthFactor: 1 - t,
                        child: ColoredBox(
                          color:
                              Theme.of(context).cardTheme.color ??
                              Theme.of(context).colorScheme.surface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children: [
            for (final e in etats)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(iconeEtat(e), size: 16, color: couleurEtat(context, e)),
                  const SizedBox(width: 4),
                  Text(
                    '${libelleEtat(e)} · ${plages.where((p) => p.etat == e).fold<int>(0, (s, p) => s + p.minutes)} min',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

/// Pareto : barres triées par minutes perdues et ligne de cumul.
class ParetoAnime extends StatelessWidget {
  const ParetoAnime({super.key, required this.causes});

  final List<CauseArret> causes;

  @override
  Widget build(BuildContext context) {
    final accent = CouleursTrs.de(context).oee;
    final texte = Theme.of(context).colorScheme.onSurfaceVariant;
    return Column(
      children: [
        SizedBox(
          height: 220,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: _duree(context, 1100),
            curve: Curves.easeOutCubic,
            builder: (context, t, _) => CustomPaint(
              size: Size.infinite,
              painter: _ParetoPainter(
                causes,
                t,
                accent,
                Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final c in causes)
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${c.libelle.replaceFirst(' ', '\n')}\n${c.minutes} min',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: texte),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _ParetoPainter extends CustomPainter {
  _ParetoPainter(this.causes, this.t, this.accent, this.grille);
  final List<CauseArret> causes;
  final double t;
  final Color accent, grille;

  @override
  void paint(Canvas canvas, Size size) {
    final n = causes.length;
    final total = causes.fold<int>(0, (s, c) => s + c.minutes);
    final maxi = causes.first.minutes;
    final largeurCase = size.width / n;
    final haut = size.height - 8;

    for (var i = 1; i <= 4; i++) {
      final y = haut - haut * i / 4;
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        Paint()
          ..color = grille
          ..strokeWidth = 1,
      );
    }

    var cumul = 0;
    final points = <Offset>[];
    for (var i = 0; i < n; i++) {
      final c = causes[i];
      // Cascade : chaque barre démarre un peu après la précédente.
      final ti = Curves.easeOutCubic.transform(
        ((t * (n + 2) - i) / 2).clamp(0.0, 1.0),
      );
      final h = haut * 0.92 * (c.minutes / maxi) * ti;
      final x = i * largeurCase + largeurCase * 0.2;
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(x, haut - h, largeurCase * 0.6, h),
          topLeft: const Radius.circular(6),
          topRight: const Radius.circular(6),
        ),
        Paint()..color = c.couleur,
      );
      cumul += c.minutes;
      points.add(
        Offset(
          i * largeurCase + largeurCase / 2,
          haut - haut * 0.92 * (cumul / total) * t,
        ),
      );
    }

    final ligne = Path()..moveTo(points.first.dx, points.first.dy);
    for (final p in points.skip(1)) {
      ligne.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(
      ligne,
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    for (final p in points) {
      canvas.drawCircle(p, 4.5, Paint()..color = accent);
    }
  }

  @override
  bool shouldRepaint(_ParetoPainter old) => old.t != t || old.causes != causes;
}
