// Fait apparaître son contenu en fondu, avec un glissement vers le haut.
import 'package:material_ui/material_ui.dart';

class Apparition extends StatelessWidget {
  const Apparition({super.key, required this.child, this.rang = 0});

  final Widget child;

  /// Place dans la page : chaque rang retarde la fin de l'animation (effet de cascade).
  final int rang;

  @override
  Widget build(BuildContext context) {
    // Respect du réglage « réduire les animations » du système.
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 400 + 100 * rang),
      curve: Curves.easeOutCubic,
      builder: (context, t, enfant) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 28 * (1 - t)),
          child: enfant,
        ),
      ),
      child: child,
    );
  }
}
