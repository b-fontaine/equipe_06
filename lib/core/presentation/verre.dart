// Style « verre » : fond coloré de l'application, bord lumineux des cartes et barre du haut floutée.
import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

/// Fond de toute l'application. Du froid au chaud, comme ce que mesurent les capteurs de la ligne.
class FondAmbiance extends StatelessWidget {
  const FondAmbiance({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final sombre = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(child: CustomPaint(painter: _FondPainter(sombre))),
        child,
      ],
    );
  }
}

class _FondPainter extends CustomPainter {
  const _FondPainter(this.sombre);
  final bool sombre;

  @override
  void paint(Canvas canvas, Size size) {
    final zone = Offset.zero & size;
    canvas.drawRect(
      zone,
      Paint()
        ..color = sombre ? const Color(0xFF0D111B) : const Color(0xFFEDF0F6),
    );
    final halos = sombre
        ? const [Color(0xFF232865), Color(0xFF0D3544), Color(0xFF38241E)]
        : const [Color(0xFFC9D2FF), Color(0xFFC4ECEF), Color(0xFFFFE2C9)];
    const centres = [
      Alignment(-0.9, -0.9),
      Alignment(1, -0.2),
      Alignment(-0.3, 1.2),
    ];
    for (var i = 0; i < halos.length; i++) {
      canvas.drawRect(
        zone,
        Paint()
          ..shader = RadialGradient(
            center: centres[i],
            radius: 0.8,
            colors: [halos[i], halos[i].withValues(alpha: 0)],
          ).createShader(zone),
      );
    }
  }

  @override
  bool shouldRepaint(_FondPainter old) => old.sombre != sombre;
}

/// Bord d'une plaque de verre : reflet vif en haut à gauche, rappel en bas à droite, ombre portée.
class BordVerre extends RoundedRectangleBorder {
  const BordVerre({
    super.borderRadius,
    required this.reflet,
    required this.ombre,
  });

  final Color reflet, ombre;

  @override
  BordVerre copyWith({BorderSide? side, BorderRadiusGeometry? borderRadius}) =>
      BordVerre(
        borderRadius: borderRadius ?? this.borderRadius,
        reflet: reflet,
        ombre: ombre,
      );

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final forme = borderRadius.resolve(textDirection).toRRect(rect);
    // Ombre dessinée seulement autour : sous une plaque translucide, elle se verrait à travers.
    canvas
      ..save()
      ..clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(rect.inflate(64))
          ..addRRect(forme),
      )
      ..drawRRect(
        forme.shift(const Offset(0, 12)),
        Paint()
          ..color = ombre
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20),
      )
      ..restore();
    Color force(double f) => reflet.withValues(alpha: reflet.a * f);
    canvas.drawRRect(
      forme.deflate(0.6),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [reflet, force(0.25), force(0.2), force(0.7)],
          stops: const [0, 0.35, 0.7, 1],
        ).createShader(rect),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is BordVerre &&
      other.borderRadius == borderRadius &&
      other.reflet == reflet &&
      other.ombre == ombre;

  @override
  int get hashCode => Object.hash(borderRadius, reflet, ombre);
}

/// Capsule de verre de la barre du haut : le contenu qui défile dessous est flouté.
class BarreVerre extends StatelessWidget {
  const BarreVerre({super.key});

  @override
  Widget build(BuildContext context) {
    final sombre = Theme.of(context).brightness == Brightness.dark;
    const rayon = BorderRadius.all(Radius.circular(28));
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: ClipRRect(
          borderRadius: rayon,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: Container(
              constraints: const BoxConstraints.expand(),
              decoration: ShapeDecoration(
                color: sombre
                    ? const Color(0xB31A2030)
                    : const Color(0xB3FFFFFF),
                shape: BordVerre(
                  borderRadius: rayon,
                  reflet: Color(sombre ? 0x59FFFFFF : 0xFFFFFFFF),
                  ombre: const Color(0x00000000),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Fondu entre deux écrans : leurs fonds sont transparents, ils ne doivent pas se superposer.
class TransitionFondu extends PageTransitionsBuilder {
  const TransitionFondu();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => FadeTransition(
    opacity: CurveTween(curve: const Interval(0.4, 1)).animate(animation),
    child: FadeTransition(
      opacity: ReverseAnimation(
        CurvedAnimation(
          parent: secondaryAnimation,
          curve: const Interval(0, 0.4),
        ),
      ),
      child: child,
    ),
  );
}
