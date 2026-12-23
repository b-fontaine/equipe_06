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

  void _survol(PointerEvent e) {
    // Pas de LayoutBuilder : il est interdit sous l'IntrinsicHeight du tableau de bord.
    final taille = context.size!;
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
    return MouseRegion(
      onHover: _survol,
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
            const SizedBox(width: 124),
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
                width: 124,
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
