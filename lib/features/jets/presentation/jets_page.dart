// Écran des jets : lancer un dé, voir réussite ou échec, consulter et vider l'historique.
import 'dart:ui' show ImageFilter;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/presentation/apparition.dart';
import '../../../core/presentation/selecteur_de_role.dart';
import '../../../core/presentation/theme_app.dart';
import '../../trs/presentation/trs_page.dart';
import '../domain/entities/jet.dart';
import 'jets_cubit.dart';
import 'jets_state.dart';

class JetsPage extends StatelessWidget {
  const JetsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Le contenu défile sous la barre : le flou de la barre laisse deviner ce qui passe dessous.
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Jets de dé'),
        flexibleSpace: const _VerreDepoli(),
        actions: [
          // Ouvre le tableau de bord TRS de la ligne 4.
          IconButton(
            tooltip: 'Tableau de bord TRS',
            icon: const Icon(Icons.insights_rounded),
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute<void>(builder: (_) => const TrsPage())),
          ),
          const Padding(
            padding: .symmetric(horizontal: 8),
            child: SelecteurDeRole(),
          ),
        ],
      ),
      // Hors de la barre : sur mobile, elle n'a pas la place pour un bouton de plus.
      floatingActionButton: FloatingActionButton(
        tooltip: 'Disponibilité du quart',
        onPressed: () => Navigator.pushNamed(context, '/disponibilite'),
        child: const Icon(Icons.timer_outlined),
      ),
      body: BlocConsumer<JetsCubit, JetsState>(
        // Effet ponctuel : listenWhen choisit les états à écouter (ceux qui portent une
        // alerte) ; le motif du listener refait le test pour lire le message sans « ! ».
        listenWhen: (avant, apres) => apres is JetsPret && apres.alerte != null,
        listener: (context, state) {
          if (state case JetsPret(alerte: final message?)) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(message)));
          }
        },
        builder: (context, state) => switch (state) {
          JetsChargement() => const Center(child: CircularProgressIndicator()),
          JetsErreur(:final message) => Center(child: Text(message)),
          JetsPret() => _Contenu(state),
        },
      ),
    );
  }
}

/// Fond de barre en verre dépoli : un flou de 20 px sur ce qui passe derrière.
class _VerreDepoli extends StatelessWidget {
  const _VerreDepoli();

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _Contenu extends StatelessWidget {
  const _Contenu(this.state);

  final JetsPret state;

  @override
  Widget build(BuildContext context) {
    // Le contenu commence sous la barre translucide.
    final haut = MediaQuery.paddingOf(context).top + kToolbarHeight + 24;
    final dernier = state.dernierJet;
    final gauche = <Widget>[
      const Apparition(child: _Commandes()),
      if (dernier != null) ...[
        const SizedBox(height: 16),
        _Resultat(jet: dernier),
      ],
    ];
    final droite = Apparition(
      rang: 1,
      child: _Historique(jets: state.historique),
    );
    return LayoutBuilder(
      builder: (context, contraintes) {
        // Deux colonnes sur un grand écran, une seule sur un écran étroit.
        final large = contraintes.maxWidth >= 900;
        final marge = large ? 32.0 : 16.0;
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(marge, haut, marge, 96),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: large ? 1040 : 640),
              child: large
                  ? Row(
                      crossAxisAlignment: .start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: .stretch,
                            children: gauche,
                          ),
                        ),
                        const SizedBox(width: 24),
                        Expanded(child: droite),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: .stretch,
                      children: [...gauche, const SizedBox(height: 24), droite],
                    ),
            ),
          ),
        );
      },
    );
  }
}

class _Commandes extends StatelessWidget {
  const _Commandes();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<JetsCubit>();
    return Card(
      child: Padding(
        padding: const .all(24),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Text(
              'Degré de difficulté : ${JetsCubit.ddDemonstration}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                // Action principale en plein, action secondaire en contour.
                FilledButton(
                  onPressed: cubit.lancer,
                  child: const Text('Lancer le dé'),
                ),
                OutlinedButton(
                  onPressed: cubit.vider,
                  child: const Text('Vider l’historique'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Dernier jet : la carte arrive en grossissant, la pastille rebondit.
class _Resultat extends StatelessWidget {
  const _Resultat({required this.jet});

  final Jet jet;

  @override
  Widget build(BuildContext context) {
    final couleur = _couleur(context, jet);
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      switchInCurve: Curves.easeOutBack,
      transitionBuilder: (enfant, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(scale: animation, child: enfant),
      ),
      child: Card(
        key: ValueKey(jet),
        child: Padding(
          padding: const .all(24),
          child: Row(
            children: [
              _Pastille(jet: jet, couleur: couleur),
              const SizedBox(width: 20),
              Expanded(
                child: Text(
                  'Dernier jet : ${jet.valeur} · ${_verdict(jet)}',
                  key: const Key('dernier_jet'),
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(color: couleur),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pastille ronde : elle tourne en rebondissant et le chiffre monte jusqu'à la valeur du dé.
class _Pastille extends StatelessWidget {
  const _Pastille({required this.jet, required this.couleur});

  final Jet jet;
  final Color couleur;

  @override
  Widget build(BuildContext context) {
    // Décor : le texte à côté dit déjà tout, on l'écarte de la lecture d'écran.
    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 1000),
        curve: Curves.elasticOut,
        builder: (context, t, _) {
          // La courbe élastique dépasse 1 : on borne le chiffre à la valeur du dé.
          final avancement = t.clamp(0.0, 1.0).toDouble();
          return Transform.rotate(
            angle: (1 - t) * -2.5,
            child: Transform.scale(
              scale: t,
              child: Container(
                width: 72,
                height: 72,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: couleur.withValues(alpha: 0.10),
                  border: Border.all(color: couleur, width: 2),
                ),
                child: Text(
                  '${(jet.valeur * avancement).round()}',
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(color: couleur),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Historique extends StatelessWidget {
  const _Historique({required this.jets});

  final List<Jet> jets;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        Text('Historique', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        Card(
          child: jets.isEmpty
              ? const _Vide()
              : Column(
                  children: [
                    for (final (i, jet) in jets.indexed) ...[
                      if (i > 0) const Divider(height: 1),
                      // Chaque ligne entre en fondu, les premières avec un peu de retard.
                      Apparition(
                        key: ValueKey(jet),
                        rang: i < 5 ? i : 5,
                        child: ListTile(
                          title: Text('${jet.valeur} contre ${jet.dd}'),
                          trailing: _Verdict(jet: jet),
                        ),
                      ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

class _Vide extends StatelessWidget {
  const _Vide();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const .all(32),
      child: Column(
        children: [
          Icon(
            Icons.casino_outlined,
            size: 56,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 12),
          const Text('Aucun jet enregistré.', textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

/// Verdict en pastille : l'icône et le mot s'ajoutent à la couleur (jamais la couleur seule).
class _Verdict extends StatelessWidget {
  const _Verdict({required this.jet});

  final Jet jet;

  @override
  Widget build(BuildContext context) {
    final couleur = _couleur(context, jet);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: couleur.withValues(alpha: 0.10),
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const .symmetric(horizontal: 12, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              jet.reussi ? Icons.check_circle : Icons.cancel,
              size: 16,
              color: couleur,
            ),
            const SizedBox(width: 6),
            Text(
              _verdict(jet),
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: couleur),
            ),
          ],
        ),
      ),
    );
  }
}

String _verdict(Jet jet) => jet.reussi ? 'Réussite' : 'Échec';

Color _couleur(BuildContext context, Jet jet) {
  final sens = Theme.of(context).extension<CouleursSens>()!;
  return jet.reussi ? sens.succes : sens.alerte;
}
