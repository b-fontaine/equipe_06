// Widgets d'immersion des vues TRS, sans bibliothèque : pseudo-3D dessiné à la main.
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'modeles_vue.dart';
import 'widgets_animes.dart';

bool _calme(BuildContext context) => MediaQuery.disableAnimationsOf(context);

/// Incline légèrement son contenu vers la souris (perspective), puis le remet à plat.
class Carte3D extends StatefulWidget {
  const Carte3D({super.key, required this.child});
  final Widget child;

  @override
  State<Carte3D> createState() => _Carte3DState();
}

class _Carte3DState extends State<Carte3D> {
  Offset _incl = Offset.zero; // de -1 à 1 sur chaque axe

  void _survol(PointerEvent e, Size taille) {
    setState(() {
      _incl = Offset(
        (e.localPosition.dx / taille.width - 0.5) * 2,
        (e.localPosition.dy / taille.height - 0.5) * 2,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_calme(context)) return widget.child;
    return LayoutBuilder(
      builder: (context, c) {
        final taille = Size(
          c.maxWidth,
          c.maxHeight.isFinite ? c.maxHeight : 200,
        );
        return MouseRegion(
          onHover: (e) => _survol(e, taille),
          onExit: (_) => setState(() => _incl = Offset.zero),
          child: TweenAnimationBuilder<Offset>(
            tween: Tween(begin: Offset.zero, end: _incl),
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            builder: (context, v, enfant) => Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0012)
                ..rotateX(-v.dy * 0.07)
                ..rotateY(v.dx * 0.07),
              child: enfant,
            ),
            child: widget.child,
          ),
        );
      },
    );
  }
}

/// Pastille qui pulse deux fois à l'apparition (pas de boucle sur un écran de données).
class PulseDeuxFois extends StatelessWidget {
  const PulseDeuxFois({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (_calme(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1200),
      builder: (context, t, enfant) => Transform.scale(
        scale: 1 + 0.08 * math.sin(t * math.pi * 4).abs() * (1 - t),
        child: enfant,
      ),
      child: child,
    );
  }
}

/// Ligne 4 vue en perspective isométrique : un convoyeur, 6 postes, des pièces qui avancent.
/// L'intensité de chaque poste suit son TRS pour le quart choisi.
class ConvoyeurIso extends StatefulWidget {
  const ConvoyeurIso({
    super.key,
    required this.machines,
    required this.valeurs,
  });

  final List<MachineVue> machines;

  /// TRS de chaque machine, en dixièmes de point.
  final List<int?> valeurs;

  @override
  State<ConvoyeurIso> createState() => _ConvoyeurIsoState();
}

class _ConvoyeurIsoState extends State<ConvoyeurIso>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 9),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_calme(context)) {
      _ctrl.stop();
    } else if (!_ctrl.isAnimating) {
      _ctrl.repeat();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = CouleursTrs.de(context);
    final theme = Theme.of(context);
    final valeurs = widget.valeurs;
    return Semantics(
      label:
          'Vue isométrique de la ligne 4 : ${[for (var i = 0; i < valeurs.length; i++) '${widget.machines[i].nomCourt} ${formaterPourcent(valeurs[i])}'].join(', ')}',
      child: ExcludeSemantics(
        child: SizedBox(
          height: 240,
          child: AnimatedBuilder(
            animation: _ctrl,
            builder: (context, _) => CustomPaint(
              size: Size.infinite,
              painter: _ConvoyeurPainter(
                phase: _calme(context) ? 0.3 : _ctrl.value,
                valeurs: valeurs,
                accent: c.oee,
                bande: theme.colorScheme.onSurfaceVariant,
                texte: theme.colorScheme.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Color _nuance(Color c, double l) {
  final h = HSLColor.fromColor(c);
  return h.withLightness((h.lightness + l).clamp(0.0, 1.0)).toColor();
}

void _cube(Canvas canvas, Offset o, double w, double d, Color base) {
  final h = w / 2;
  Path poly(List<Offset> p) => Path()..addPolygon(p, true);
  canvas.drawPath(
    poly([
      Offset(o.dx - w, o.dy - h),
      o,
      Offset(o.dx, o.dy - d),
      Offset(o.dx - w, o.dy - h - d),
    ]),
    Paint()..color = _nuance(base, -0.08),
  );
  canvas.drawPath(
    poly([
      Offset(o.dx + w, o.dy - h),
      o,
      Offset(o.dx, o.dy - d),
      Offset(o.dx + w, o.dy - h - d),
    ]),
    Paint()..color = _nuance(base, -0.18),
  );
  canvas.drawPath(
    poly([
      Offset(o.dx, o.dy - d),
      Offset(o.dx - w, o.dy - h - d),
      Offset(o.dx, o.dy - 2 * h - d),
      Offset(o.dx + w, o.dy - h - d),
    ]),
    Paint()..color = _nuance(base, 0.08),
  );
}

class _ConvoyeurPainter extends CustomPainter {
  _ConvoyeurPainter({
    required this.phase,
    required this.valeurs,
    required this.accent,
    required this.bande,
    required this.texte,
  });

  final double phase;
  final List<int?> valeurs;
  final Color accent, bande, texte;

  @override
  void paint(Canvas canvas, Size size) {
    final a = Offset(size.width * 0.04, size.height * 0.80);
    final b = Offset(size.width * 0.96, size.height * 0.36);
    const v = Offset(26, 13); // épaisseur de la bande, dans l'axe iso
    final ligne = b - a;

    // Bande transporteuse : dessus, puis tranche avant.
    canvas.drawPath(
      Path()..addPolygon([a, b, b + v, a + v], true),
      Paint()..color = bande.withValues(alpha: 0.22),
    );
    canvas.drawPath(
      Path()..addPolygon([
        a + v,
        b + v,
        b + v + const Offset(0, 8),
        a + v + const Offset(0, 8),
      ], true),
      Paint()..color = bande.withValues(alpha: 0.4),
    );

    Offset sur(double f) => a + ligne * f + v / 2;

    // Pièces qui avancent le long de la bande.
    const nb = 9;
    for (var i = 0; i < nb; i++) {
      final f = ((i / nb) + phase) % 1.0;
      _cube(canvas, sur(f), 7, 9, bande.withValues(alpha: 0.9));
    }

    // Postes : un bloc par poste, plus intense quand le TRS est haut.
    for (var i = 0; i < valeurs.length; i++) {
      final f = (i + 0.7) / (valeurs.length + 0.4);
      final val = valeurs[i];
      final base = val == null
          ? bande.withValues(alpha: 0.5)
          : Color.lerp(
              bande.withValues(alpha: 0.6),
              accent,
              0.35 + 0.65 * val / 1000,
            )!;
      final centre = sur(f) + const Offset(0, -8);
      final hauteur = 22 + (val ?? 0) / 1000 * 22;
      _cube(canvas, centre, 17, hauteur, base);
      final etiquette = TextPainter(
        text: TextSpan(
          text: 'M${i + 1}\n${formaterPourcent(val)}',
          style: TextStyle(
            color: texte,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            height: 1.25,
          ),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout();
      etiquette.paint(
        canvas,
        Offset(
          centre.dx - etiquette.width / 2,
          centre.dy - hauteur - 17 - etiquette.height,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(_ConvoyeurPainter old) =>
      old.phase != phase || old.valeurs != valeurs || old.accent != accent;
}

/// Carte de chaleur poste × quart : la teinte suit le TRS, la valeur reste écrite dans la case.
class CarteChaleur extends StatelessWidget {
  const CarteChaleur({
    super.key,
    required this.donnees,
    required this.quartChoisi,
    required this.surChoix,
  });

  final DonneesTableau donnees;
  final int quartChoisi;
  final ValueChanged<int> surChoix;

  @override
  Widget build(BuildContext context) {
    final c = CouleursTrs.de(context);
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final DonneesTableau(:quarts, :machines, :chaleur) = donnees;
    return Column(
      children: [
        Row(
          children: [
            const SizedBox(width: 96),
            for (var q = 0; q < quarts.length; q++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    quarts[q].titre,
                    textAlign: TextAlign.center,
                    style: style?.copyWith(
                      fontWeight: q == quartChoisi ? FontWeight.w700 : null,
                    ),
                  ),
                ),
              ),
          ],
        ),
        for (var p = 0; p < machines.length; p++)
          Row(
            children: [
              SizedBox(
                width: 96,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(machines[p].nomCourt, style: style),
                ),
              ),
              for (var q = 0; q < quarts.length; q++)
                Expanded(
                  child: _Case(
                    valeur: chaleur[p][q],
                    couleur: c.oee,
                    choisie: q == quartChoisi,
                    rang: p + q,
                    surTap: () => surChoix(q),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _Case extends StatelessWidget {
  const _Case({
    required this.valeur,
    required this.couleur,
    required this.choisie,
    required this.rang,
    required this.surTap,
  });

  final int? valeur;
  final Color couleur;
  final bool choisie;
  final int rang;
  final VoidCallback surTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cible = valeur == null ? 0.0 : 0.12 + 0.6 * valeur! / 1000;
    return Padding(
      padding: const EdgeInsets.all(2),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: cible),
        duration: _calme(context)
            ? Duration.zero
            : Duration(milliseconds: 500 + 40 * rang),
        curve: Curves.easeOutCubic,
        builder: (context, a, _) => InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: surTap,
          child: Container(
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: couleur.withValues(alpha: a),
              borderRadius: BorderRadius.circular(10),
              border: choisie
                  ? Border.all(color: theme.colorScheme.onSurface, width: 2)
                  : null,
            ),
            child: Text(
              valeur == null ? 'n.c.' : formaterPourcent(valeur),
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
