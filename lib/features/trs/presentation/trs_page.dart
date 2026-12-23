// Tableau de bord TRS de la ligne 4 : OEE (D, P, Q), frise du quart, Pareto des arrêts,
// avancement des OF et pannes sans ticket GMAO. Données fictives.
import 'package:material_ui/material_ui.dart';

import '../../../core/presentation/apparition.dart';
import 'donnees_demo.dart';
import 'liens_catalogue.dart';
import 'modeles_vue.dart';
import 'widgets_animes.dart';
import 'widgets_immersion.dart';

/// Tableau de bord sur des valeurs figées : il essaie les widgets sans base de données.
class TrsPage extends StatefulWidget {
  const TrsPage({super.key});

  @override
  State<TrsPage> createState() => _TrsPageState();
}

class _TrsPageState extends State<TrsPage> {
  int _quart = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('TRS de la ligne 4')),
    body: TableauTrs(
      donnees: donneesDemo,
      choisi: _quart,
      surQuart: (i) => setState(() => _quart = i),
      surRegulariser: (_) {},
    ),
  );
}

/// Les 4 vues du TRS. [entete] s'affiche au-dessus des quarts, [saisie] sous la frise.
class TableauTrs extends StatelessWidget {
  const TableauTrs({
    super.key,
    required this.donnees,
    required this.choisi,
    required this.surQuart,
    required this.surRegulariser,
    this.entete,
    this.saisie,
  });

  final DonneesTableau donnees;
  final int choisi;
  final ValueChanged<int> surQuart;
  final ValueChanged<PanneSansTicket> surRegulariser;
  final Widget? entete;
  final Widget? saisie;

  @override
  Widget build(BuildContext context) {
    final quart = donnees.quarts[choisi];
    return LayoutBuilder(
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
                  if (entete != null) ...[entete!, const SizedBox(height: 24)],
                  Apparition(
                    child: _Selecteur(donnees.quarts, choisi, surQuart),
                  ),
                  const SizedBox(height: 24),
                  Apparition(rang: 1, child: _VueOee(quart)),
                  const SizedBox(height: 24),
                  Apparition(rang: 2, child: _CarteFrise(quart)),
                  const SizedBox(height: 24),
                  if (saisie != null) ...[saisie!, const SizedBox(height: 24)],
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
                          ConvoyeurIso(
                            machines: donnees.machines,
                            valeurs: [
                              for (final l in donnees.chaleur) l[choisi],
                            ],
                          ),
                          const SizedBox(height: 16),
                          const _GammeCapteurs(),
                          const SizedBox(height: 16),
                          _ListeMachines(donnees, choisi),
                          const SizedBox(height: 16),
                          LiensCatalogue(machines: donnees.machines),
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
                            donnees: donnees,
                            quartChoisi: choisi,
                            surChoix: surQuart,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Apparition(
                    rang: 3,
                    child: large
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: _CartePareto(donnees)),
                              const SizedBox(width: 24),
                              Expanded(child: _CarteOf(donnees.ofs)),
                            ],
                          )
                        : Column(
                            children: [
                              _CartePareto(donnees),
                              const SizedBox(height: 24),
                              _CarteOf(donnees.ofs),
                            ],
                          ),
                  ),
                  const SizedBox(height: 24),
                  Apparition(
                    rang: 4,
                    child: _CartePannes(donnees.pannes, surRegulariser),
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
    );
  }
}

class _Selecteur extends StatelessWidget {
  const _Selecteur(this.quarts, this.choisi, this.surChoix);
  final List<QuartVue> quarts;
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
        for (var i = 0; i < quarts.length; i++)
          ChoiceChip(
            label: Text(quarts[i].titre),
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
  final QuartVue quart;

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
        detail: quart.detailPerformance,
        plafonnee: quart.performancePlafonnee,
      ),
      _CarteComposante(
        lettre: 'Q',
        nom: 'Qualité',
        couleur: c.q,
        dixiemes: quart.qualite,
        detail: quart.detailQualite,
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
  final QuartVue quart;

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

class _CartePareto extends StatefulWidget {
  const _CartePareto(this.donnees);
  final DonneesTableau donnees;

  @override
  State<_CartePareto> createState() => _CarteParetoState();
}

class _CarteParetoState extends State<_CartePareto> {
  bool _campagne = false;

  @override
  Widget build(BuildContext context) {
    final campagne = widget.donnees.causesCampagne;
    final causes = _campagne ? campagne! : widget.donnees.causes;
    final total = causes.fold<int>(0, (s, c) => s + c.minutes);
    return _Carte(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Titre(
            'Pareto des arrêts',
            sousTitre: '$total min perdues, classées par cause · ligne : cumul',
          ),
          if (campagne != null) ...[
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Ce quart')),
                ButtonSegment(value: true, label: Text('Campagne')),
              ],
              selected: {_campagne},
              onSelectionChanged: (choix) =>
                  setState(() => _campagne = choix.single),
            ),
            const SizedBox(height: 16),
          ],
          if (causes.isEmpty)
            const Text('Aucun arrêt non planifié sur ce quart.')
          else
            ParetoAnime(causes: causes),
        ],
      ),
    );
  }
}

class _CarteOf extends StatelessWidget {
  const _CarteOf(this.ofs);
  final List<OfVue> ofs;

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
            sousTitre: 'pièces bonnes au dernier poste / quantité lancée',
          ),
          for (final of in ofs) ...[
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
/// aux postes 1, 2 et 4 (docs/usine_fictive.md) : information, pas de sélecteur pour l'instant.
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
          'Changer de modèle demande de changer les composants aux postes 1 (approvisionnement), 2 (brasage) et 4 (vissage) : ces arrêts sont de type « changement de série ».',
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
  const _ListeMachines(this.donnees, this.quart);
  final DonneesTableau donnees;
  final int quart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final DonneesTableau(:machines, :chaleur) = donnees;
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (var i = 0; i < machines.length; i++)
          Container(
            width: 260,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            child: Row(
              children: [
                CircleAvatar(radius: 14, child: Text('${machines[i].numero}')),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        machines[i].nomCourt,
                        style: theme.textTheme.titleSmall,
                      ),
                      Text(
                        machines[i].machine,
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
                  chaleur[i][quart] == null
                      ? 'n.c.'
                      : formaterPourcent(chaleur[i][quart]),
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
