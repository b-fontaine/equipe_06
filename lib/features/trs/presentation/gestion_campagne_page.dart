// Écran de gestion (S1) : création, modification et suppression des postes, OF, quarts et déclarations.
// Réservé au responsable : le cas d'usage refuse les autres rôles, et l'écran l'indique.
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/roles/role.dart';
import '../../../core/heure_de_paris.dart';
import '../../../core/presentation/role_cubit.dart';
import '../../../core/presentation/verre.dart';
import '../domain/entities/campagne.dart';
import '../domain/entities/declaration.dart';
import 'campagne_cubit.dart';
import 'campagne_state.dart';
import 'vue_campagne.dart';

class GestionCampagnePage extends StatelessWidget {
  const GestionCampagnePage({super.key});

  @override
  Widget build(BuildContext context) {
    if (context.watch<RoleCubit>().state != Role.responsable) {
      return Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          title: const Text('Gestion des données'),
          flexibleSpace: const BarreVerre(),
        ),
        body: const Center(child: Text('Réservé au responsable.')),
      );
    }
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Gestion des données'),
        flexibleSpace: const BarreVerre(),
      ),
      body: BlocBuilder<CampagneCubit, CampagneState>(
        builder: (context, etat) => switch (etat) {
          CampagneChargement() => const Center(
            child: CircularProgressIndicator(),
          ),
          CampagneErreur(:final message) => Center(child: Text(message)),
          CampagnePret(:final campagne, :final jour) => ListView(
            padding:
                const EdgeInsets.all(16) +
                EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
            children: [
              _Section(
                titre: 'Postes',
                action: 'Nouveau poste',
                surAction: () => _nouveauPoste(context),
                enfants: [
                  for (final p in campagne.postes)
                    ListTile(
                      title: Text('${p.code} · ${p.nom}'),
                      subtitle: Text(
                        p.machine.isEmpty ? 'Sans machine' : p.machine,
                      ),
                      trailing: _Actions(
                        surModifier: () => _modifierPoste(context, p),
                        surSupprimer: () => _executer(
                          context,
                          context.read<CampagneCubit>().supprimerPoste(p.id),
                        ),
                      ),
                    ),
                ],
              ),
              _Section(
                titre: 'Ordres de fabrication',
                action: 'Nouvel OF',
                surAction: () => _nouvelOf(context),
                enfants: [
                  for (final o in campagne.ordres)
                    ListTile(
                      title: Text('${o.numero} · ${o.produit}'),
                      subtitle: Text(
                        'Quantité ${o.quantiteLancee} · cycle idéal ${o.tempsCycleIdealS} s',
                      ),
                      trailing: _Actions(
                        surModifier: () => _modifierOrdre(context, o),
                        surSupprimer: () => _executer(
                          context,
                          context.read<CampagneCubit>().supprimerOrdre(o.id),
                        ),
                      ),
                    ),
                ],
              ),
              _Section(
                // Le jour se choisit sur l'écran d'accueil.
                titre:
                    'Quarts du ${MaterialLocalizations.of(context).formatFullDate(jour)}',
                enfants: [
                  for (final f in campagne.fiches.where(
                    (f) =>
                        DateUtils.isSameDay(versParis(f.quart.debutUtc), jour),
                  ))
                    ExpansionTile(
                      title: Text(
                        '${_codePoste(campagne, f.posteId)} · '
                        '${heureDeParis(f.quart.debutUtc)} à ${heureDeParis(f.quart.finUtc)}',
                      ),
                      subtitle: Text(
                        '${f.arrets.length} arrêt(s), ${f.declarations.length} déclaration(s)',
                      ),
                      children: [
                        ListTile(
                          title: const Text('Supprimer ce quart'),
                          subtitle: const Text(
                            'Refusé s’il a des arrêts ou des déclarations.',
                          ),
                          trailing: const Icon(Icons.delete),
                          onTap: () => _executer(
                            context,
                            context.read<CampagneCubit>().supprimerQuart(f.id),
                          ),
                        ),
                        for (final d in f.declarations)
                          ListTile(
                            title: Text(
                              '${_numeroOf(campagne, d)} · ${d.piecesProduites} produites, ${d.piecesRebutees} rebutées',
                            ),
                            trailing: IconButton(
                              tooltip: 'Supprimer la déclaration',
                              icon: const Icon(Icons.delete),
                              onPressed: () => _executer(
                                context,
                                context
                                    .read<CampagneCubit>()
                                    .supprimerDeclaration(f.id, d.ordreId!),
                              ),
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        },
      ),
    );
  }

  /// Affiche le motif du refus, ou une confirmation.
  Future<void> _executer(BuildContext context, Future<String?> action) async {
    final motif = await action;
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(motif ?? 'Modification enregistrée.')),
    );
  }

  Future<void> _nouveauPoste(BuildContext context) async {
    final saisie = await saisirGestion(
      context,
      titre: 'Nouveau poste',
      champs: const [
        (cle: 'code', libelle: 'Code (ex. P7)', indice: ''),
        (cle: 'nom', libelle: 'Nom', indice: ''),
        (cle: 'machine', libelle: 'Machine', indice: ''),
      ],
    );
    if (saisie == null || !context.mounted) return;
    await _executer(
      context,
      context.read<CampagneCubit>().creerPoste(
        code: saisie['code']!,
        nom: saisie['nom']!,
        machine: saisie['machine']!,
      ),
    );
  }

  Future<void> _modifierPoste(BuildContext context, Poste p) async {
    final saisie = await saisirGestion(
      context,
      titre: 'Modifier le poste ${p.code}',
      champs: [
        (cle: 'nom', libelle: 'Nom', indice: p.nom),
        (
          cle: 'machine',
          libelle: 'Machine (vide : inchangée)',
          indice: p.machine,
        ),
      ],
    );
    if (saisie == null || !context.mounted) return;
    await _executer(
      context,
      context.read<CampagneCubit>().modifierPoste(
        p.id,
        nom: saisie['nom']!,
        machine: saisie['machine']!,
      ),
    );
  }

  Future<void> _nouvelOf(BuildContext context) async {
    final saisie = await saisirGestion(
      context,
      titre: 'Nouvel OF',
      champs: const [
        (cle: 'numero', libelle: 'Numéro (ex. OF-500)', indice: ''),
        (cle: 'produit', libelle: 'Produit', indice: ''),
        (cle: 'quantite', libelle: 'Quantité lancée', indice: ''),
        (cle: 'cycle', libelle: 'Temps de cycle idéal (secondes)', indice: ''),
      ],
    );
    if (saisie == null || !context.mounted) return;
    await _executer(
      context,
      context.read<CampagneCubit>().creerOrdre(
        numero: saisie['numero']!,
        produit: saisie['produit']!,
        quantiteLancee: int.tryParse(saisie['quantite']!) ?? 0,
        tempsCycleIdealS: int.tryParse(saisie['cycle']!) ?? 0,
      ),
    );
  }

  Future<void> _modifierOrdre(BuildContext context, OrdreFabrication o) async {
    final saisie = await saisirGestion(
      context,
      titre: 'Modifier ${o.numero}',
      champs: [
        (cle: 'produit', libelle: 'Produit', indice: o.produit),
        (
          cle: 'quantite',
          libelle: 'Quantité lancée',
          indice: '${o.quantiteLancee}',
        ),
        (
          cle: 'cycle',
          libelle: 'Temps de cycle idéal (secondes)',
          indice: '${o.tempsCycleIdealS}',
        ),
      ],
    );
    if (saisie == null || !context.mounted) return;
    await _executer(
      context,
      context.read<CampagneCubit>().modifierOrdre(
        o.id,
        produit: saisie['produit']!,
        quantiteLancee: int.tryParse(saisie['quantite']!) ?? 0,
        tempsCycleIdealS: int.tryParse(saisie['cycle']!) ?? 0,
      ),
    );
  }
}

String _codePoste(Campagne c, int posteId) =>
    c.postes.where((p) => p.id == posteId).map((p) => p.code).firstOrNull ??
    '?';

String _numeroOf(Campagne c, Declaration d) =>
    c.ordres.where((o) => o.id == d.ordreId).map((o) => o.numero).firstOrNull ??
    '?';

class _Section extends StatelessWidget {
  const _Section({
    required this.titre,
    required this.enfants,
    this.action,
    this.surAction,
  });

  final String titre;
  final String? action;
  final VoidCallback? surAction;
  final List<Widget> enfants;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 1100),
        padding: const .only(bottom: 24),
        child: Card(
          child: Padding(
            padding: const .all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        titre,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    if (action != null)
                      FilledButton.icon(
                        icon: const Icon(Icons.add),
                        label: Text(action!),
                        onPressed: surAction,
                      ),
                  ],
                ),
                ...enfants,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.surModifier, required this.surSupprimer});

  final VoidCallback surModifier;
  final VoidCallback surSupprimer;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Modifier',
          icon: const Icon(Icons.edit),
          onPressed: surModifier,
        ),
        IconButton(
          tooltip: 'Supprimer',
          icon: const Icon(Icons.delete),
          onPressed: surSupprimer,
        ),
      ],
    );
  }
}

/// Boîte de saisie : renvoie les valeurs saisies, ou nul si l'utilisateur annule.
Future<Map<String, String>?> saisirGestion(
  BuildContext context, {
  required String titre,
  required List<({String cle, String libelle, String indice})> champs,
}) => showDialog<Map<String, String>>(
  context: context,
  builder: (_) => _DialogueGestion(titre: titre, champs: champs),
);

class _DialogueGestion extends StatefulWidget {
  const _DialogueGestion({required this.titre, required this.champs});

  final String titre;
  final List<({String cle, String libelle, String indice})> champs;

  @override
  State<_DialogueGestion> createState() => _DialogueGestionState();
}

class _DialogueGestionState extends State<_DialogueGestion> {
  late final Map<String, TextEditingController> _controleurs = {
    for (final c in widget.champs) c.cle: TextEditingController(text: c.indice),
  };

  @override
  void dispose() {
    for (final c in _controleurs.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.titre),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final c in widget.champs)
            TextField(
              controller: _controleurs[c.cle],
              decoration: InputDecoration(labelText: c.libelle),
            ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Annuler'),
      ),
      FilledButton(
        onPressed: () => Navigator.of(context).pop({
          for (final e in _controleurs.entries) e.key: e.value.text.trim(),
        }),
        child: const Text('Enregistrer'),
      ),
    ],
  );
}
