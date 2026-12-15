// Tableau de bord TRS de la ligne 4 : OEE (D, P, Q), frise du quart, Pareto des arrêts,
// avancement des OF et pannes sans ticket GMAO. Données fictives (voir donnees_demo.dart).
import 'package:material_ui/material_ui.dart';

import '../../../core/presentation/apparition.dart';
import '../../jets/presentation/jets_page.dart';
import 'donnees_demo.dart';
import 'widgets_animes.dart';
import 'widgets_immersion.dart';

class TrsPage extends StatefulWidget {
  const TrsPage({super.key});

  @override
  State<TrsPage> createState() => _TrsPageState();
}

class _TrsPageState extends State<TrsPage> {
  int _quart = 0;
  final _pannes = [...pannesSansTicketDemo];

  @override
  Widget build(BuildContext context) {
    final quart = quartsDemo[_quart];
    return Scaffold(
      appBar: AppBar(
        title: const Text('TRS de la ligne 4'),
        actions: [
          if (!Navigator.of(context).canPop())
            TextButton.icon(
              onPressed: () => Navigator.of(
                context,
              ).push(MaterialPageRoute<void>(builder: (_) => const JetsPage())),
              icon: const Icon(Icons.casino_outlined),
              label: const Text('Jets de dé'),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, contraintes) {
          final large = contraintes.maxWidth >= 900;
          final marge = large ? 32.0 : 16.0;
          return SingleChildScrollView(
            padding: EdgeInsets.all(marge),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Apparition(
                      child: _Selecteur(
                        _quart,
                        (i) => setState(() => _quart = i),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Apparition(rang: 1, child: _VueOee(quart)),
                    const SizedBox(height: 24),
                    Apparition(rang: 2, child: _CarteFrise(quart)),
                    const SizedBox(height: 24),
                    Apparition(
                      rang: 2,
                      child: _Carte(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const _Titre(
                              'Ligne 4 : les 6 machines',
                              sousTitre: 'Pour le quart choisi. Plus le bloc est haut et coloré, plus le TRS du poste est élevé.',
                            ),
                            ConvoyeurIso(quart: _quart),
                            const SizedBox(height: 16),
                            const _GammeCapteurs(),
                            const SizedBox(height: 16),
                            _ListeMachines(_quart),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Apparition(
                      rang: 3,
                      child: _Carte(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const _Titre(
                              'TRS par poste et par quart',
                              sousTitre: 'Touchez une colonne pour changer de quart · n.c. = non calculable',
                            ),
                            CarteChaleur(
                              quartChoisi: _quart,
                              surChoix: (i) => setState(() => _quart = i),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Apparition(
                      rang: 3,
                      child: large
                          ? const Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: _CartePareto()),
                                SizedBox(width: 24),
                                Expanded(child: _CarteOf()),
                              ],
                            )
                          : const Column(
                              children: [
                                _CartePareto(),
                                SizedBox(height: 24),
                                _CarteOf(),
                              ],
                            ),
                    ),
                    const SizedBox(height: 24),
                    Apparition(
                      rang: 4,
                      child: _CartePannes(_pannes, (p) {
                        setState(() => _pannes.remove(p));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Démonstration : la panne est marquée régularisée, aucun ticket réel n’est créé.',
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Données fictives de démonstration.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Selecteur extends StatelessWidget {
  const _Selecteur(this.choisi, this.surChoix);
  final int choisi;
  final ValueChanged<int> surChoix;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('Quart', style: Theme.of(context).textTheme.titleMedium),
        for (var i = 0; i < quartsDemo.length; i++)
          ChoiceChip(
            label: Text(quartsDemo[i].titre),
            selected: i == choisi,
            shape: const StadiumBorder(),
            onSelected: (_) => surChoix(i),
          ),
      ],
    );
  }
}

class _Titre extends StatelessWidget {
  const _Titre(this.texte, {this.sousTitre});
  final String texte;
  final String? sousTitre;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(texte, style: theme.textTheme.titleLarge),
        if (sousTitre != null)
          Text(
            sousTitre!,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _Carte extends StatelessWidget {
  const _Carte({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(padding: const EdgeInsets.all(24), child: child),
  );
}

/// Vue 1 : TRS du quart en grand, puis D, P et Q côte à côte.
class _VueOee extends StatelessWidget {
  const _VueOee(this.quart);
  final QuartDemo quart;

  @override
  Widget build(BuildContext context) {
    final c = CouleursTrs.de(context);
    final theme = Theme.of(context);
    final calculable = quart.trs != null;
    final grand = _Carte(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Titre('TRS du quart', sousTitre: '${quart.titre} · ${quart.detail}'),
          Center(
            child: AnneauAnime(
              dixiemes: quart.trs,
              couleur: c.oee,
              child: calculable
                  ? CompteurPourcent(
                      dixiemes: quart.trs,
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 36,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'non calculable',
                          style: theme.textTheme.titleMedium,
                        ),
                      ],
                    ),
            ),
          ),
          if (quart.note != null) ...[
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(quart.note!, style: theme.textTheme.bodySmall),
                ),
              ],
            ),
          ],
        ],
      ),
    );

    final composantes = [
      _CarteComposante(
        lettre: 'D',
        nom: 'Disponibilité',
        couleur: c.d,
        dixiemes: quart.disponibilite,
        detail: 'requis ${quart.requisMin} min, marche ${quart.margeMin} min',
      ),
      _CarteComposante(
        lettre: 'P',
        nom: 'Performance',
        couleur: c.p,
        dixiemes: quart.performance,
        detail: 'cadence mesurée / cadence idéale',
        plafonnee: quart.performancePlafonnee,
      ),
      _CarteComposante(
        lettre: 'Q',
        nom: 'Qualité',
        couleur: c.q,
        dixiemes: quart.qualite,
        detail: 'pièces bonnes / pièces produites',
      ),
    ];

    return LayoutBuilder(
      builder: (context, contraintes) {
        if (contraintes.maxWidth >= 900) {
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 4, child: grand),
                const SizedBox(width: 24),
                for (final comp in composantes) ...[
                  Expanded(flex: 3, child: comp),
                  if (comp != composantes.last) const SizedBox(width: 16),
                ],
              ],
            ),
          );
        }
        return Column(
          children: [
            grand,
            const SizedBox(height: 16),
            for (final comp in composantes) ...[
              comp,
              const SizedBox(height: 16),
            ],
          ],
        );
      },
    );
  }
}

class _CarteComposante extends StatelessWidget {
  const _CarteComposante({
    required this.lettre,
    required this.nom,
    required this.couleur,
    required this.dixiemes,
    required this.detail,
    this.plafonnee = false,
  });

  final String lettre, nom, detail;
  final Color couleur;
  final int? dixiemes;
  final bool plafonnee;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Carte3D(
      child: _Carte(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: couleur.withValues(alpha: 0.18),
                  child: Text(
                    lettre,
                    style: TextStyle(
                      color: couleur,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(nom, style: theme.textTheme.titleMedium)),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  // Réduit le texte au lieu de le couper quand la carte est étroite.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: CompteurPourcent(
                      dixiemes: dixiemes,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                // Sans valeur, l'anneau vide laisse sa place à « non calculable ».
                if (dixiemes != null) ...[
                  const SizedBox(width: 12),
                  AnneauAnime(
                    dixiemes: dixiemes,
                    couleur: couleur,
                    taille: 64,
                    epaisseur: 8,
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            Text(
              detail,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (plafonnee) ...[
              const SizedBox(height: 12),
              PulseDeuxFois(
                child: Tooltip(
                  message: 'La performance calculée dépassait 100 % ; elle est ramenée à 100 %.',
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Chip(
                      avatar: Icon(
                        Icons.vertical_align_top_rounded,
                        size: 16,
                        color: couleur,
                      ),
                      label: const Text('Plafonnée à 100 %'),
                      shape: const StadiumBorder(),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CarteFrise extends StatelessWidget {
  const _CarteFrise(this.quart);
  final QuartDemo quart;

  @override
  Widget build(BuildContext context) => _Carte(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Titre(
          'Frise du quart',
          sousTitre: 'Durée réelle : ${quart.dureeMin} min (calculée en UTC)',
        ),
        FriseQuart(plages: quart.plages),
      ],
    ),
  );
}

class _CartePareto extends StatelessWidget {
  const _CartePareto();

  @override
  Widget build(BuildContext context) {
    final total = causesDemo.fold<int>(0, (s, c) => s + c.minutes);
    return _Carte(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Titre(
            'Pareto des arrêts',
            sousTitre: '$total min perdues, classées par cause · ligne : cumul',
          ),
          const ParetoAnime(causes: causesDemo),
        ],
      ),
    );
  }
}

class _CarteOf extends StatelessWidget {
  const _CarteOf();

  @override
  Widget build(BuildContext context) {
    final c = CouleursTrs.de(context);
    final theme = Theme.of(context);
    return _Carte(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Titre(
            'Avancement des OF',
            sousTitre: 'pièces bonnes / quantité lancée',
          ),
          for (final of in ofsDemo) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${of.numero} · ${of.produit}',
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
                if (of.bonnes >= of.lancees)
                  Icon(Icons.check_circle_rounded, size: 18, color: c.marche),
                const SizedBox(width: 4),
                Text(
                  '${of.bonnes} / ${of.lancees}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            BarreAnimee(fraction: of.bonnes / of.lancees, couleur: c.q),
            const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }
}

class _CartePannes extends StatelessWidget {
  const _CartePannes(this.pannes, this.surRegulariser);
  final List<PanneSansTicket> pannes;
  final ValueChanged<PanneSansTicket> surRegulariser;

  @override
  Widget build(BuildContext context) {
    final c = CouleursTrs.de(context);
    final theme = Theme.of(context);
    return _Carte(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Titre(
            'Pannes sans ticket GMAO',
            sousTitre: pannes.isEmpty
                ? 'Tout est régularisé'
                : '${pannes.length} à régulariser',
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: pannes.isEmpty
                ? Row(
                    children: [
                      Icon(Icons.check_circle_rounded, color: c.marche),
                      const SizedBox(width: 8),
                      const Text('Aucune panne sans ticket'),
                    ],
                  )
                : Column(
                    children: [
                      for (final p in pannes)
                        ListTile(
                          key: ValueKey(p),
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(
                            Icons.warning_amber_rounded,
                            color: c.panne,
                          ),
                          title: Text('${p.poste} · ${p.cause}'),
                          subtitle: Text('${p.quand} · ${p.dureeMin} min'),
                          trailing: FilledButton(
                            onPressed: () => surRegulariser(p),
                            child: const Text('Régulariser'),
                          ),
                        ),
                    ],
                  ),
          ),
          const SizedBox(height: 8),
          Text(
            'Consigne : aucun nom dans le commentaire d’arrêt.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Les trois modèles fabriqués sur la même ligne. Changer de modèle change les composants
/// aux postes 1 et 2 (docs/usine_fictive.md) : information, pas de sélecteur pour l'instant.
class _GammeCapteurs extends StatelessWidget {
  const _GammeCapteurs();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Trois capteurs sur cette ligne',
          style: theme.textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in gammeCapteursDemo)
              Chip(
                shape: const StadiumBorder(),
                avatar: const Icon(Icons.thermostat_rounded, size: 18),
                label: Text('${c.modele} · ${c.plage}'),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Changer de modèle demande de changer les composants aux postes 1 (approvisionnement) et 2 (brasage) : ces arrêts sont de type « changement de série ».',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// Liste des 6 machines avec le TRS du poste pour le quart choisi (mêmes données que la vue 3D).
class _ListeMachines extends StatelessWidget {
  const _ListeMachines(this.quart);
  final int quart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (var i = 0; i < machinesLigne4.length; i++)
          Container(
            width: 260,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  child: Text('${machinesLigne4[i].numero}'),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        machinesLigne4[i].nomCourt,
                        style: theme.textTheme.titleSmall,
                      ),
                      Text(
                        machinesLigne4[i].machine,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  // « n.c. » comme dans le tableau : la place manque pour le texte entier.
                  chaleurDemo[i][quart] == null
                      ? 'n.c.'
                      : formaterPourcent(chaleurDemo[i][quart]),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
