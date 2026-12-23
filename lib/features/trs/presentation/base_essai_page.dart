// Écran « Base de données » : les deux mois d'atelier inventés, en lecture seule.
// Réservé au responsable : le cas d'usage refuse les autres rôles, et l'écran l'indique.
import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/roles/role.dart';
import '../../../core/heure_de_paris.dart';
import '../../../core/presentation/role_cubit.dart';
import '../../../core/presentation/verre.dart';
import '../domain/repositories/base_essai.dart';
import 'base_essai_cubit.dart';

/// Une colonne : son nom dans le fichier, son titre, sa part de largeur.
typedef _Colonne = (String cle, String titre, int part);

const _tables = <TableEssai, (String, List<_Colonne>)>{
  TableEssai.trs: (
    'Quarts et TRS',
    [
      ('poste', 'Poste', 2),
      ('quart_debut_utc', 'Début du quart', 4),
      ('requis_min', 'Requis (min)', 3),
      ('marche_min', 'Marche (min)', 3),
      ('disponibilite', 'Disponibilité (%)', 3),
      ('performance', 'Performance (%)', 3),
      ('qualite', 'Qualité (%)', 3),
      ('trs', 'TRS (%)', 2),
    ],
  ),
  TableEssai.arrets: (
    'Arrêts',
    [
      ('poste', 'Poste', 2),
      ('debut_utc', 'Début', 4),
      ('fin_utc', 'Fin', 4),
      ('categorie', 'Catégorie', 4),
      ('commentaire', 'Cause', 6),
      ('ticket_gmao', 'Ticket', 3),
    ],
  ),
  TableEssai.declarations: (
    'Pièces',
    [
      ('poste', 'Poste', 2),
      ('quart_debut_utc', 'Début du quart', 4),
      ('numero_of', 'OF', 3),
      ('pieces_produites', 'Produites', 3),
      ('pieces_rebutees', 'Rebutées', 3),
    ],
  ),
  TableEssai.ordres: (
    'Ordres de fabrication',
    [
      ('numero_of', 'OF', 3),
      ('produit', 'Produit', 4),
      ('quantite_lancee', 'Quantité lancée', 3),
      ('temps_cycle_ideal_s', 'Cycle idéal (s)', 3),
    ],
  ),
  TableEssai.postes: (
    'Postes',
    [('code', 'Code', 1), ('nom', 'Nom', 3), ('machine', 'Machine', 5)],
  ),
};

const _categories = {
  'pause': 'Pause',
  'maintenance_preventive': 'Maintenance préventive',
  'etalonnage': 'Étalonnage',
  'panne': 'Panne',
  'changement_serie': 'Changement de série',
  'attente_matiere': 'Attente matière',
  'micro_arret': 'Micro-arrêt',
};

String _texte(String cle, String valeur) {
  if (cle == 'categorie') return _categories[valeur] ?? valeur;
  if (!cle.endsWith('_utc')) return valeur;
  final d = versParis(DateTime.parse(valeur));
  String deux(int n) => '$n'.padLeft(2, '0');
  return '${deux(d.day)}/${deux(d.month)}/${d.year} ${deux(d.hour)}:${deux(d.minute)}';
}

class BaseEssaiPage extends StatelessWidget {
  const BaseEssaiPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final responsable = context.watch<RoleCubit>().state == Role.responsable;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Base de données'),
        flexibleSpace: const BarreVerre(),
      ),
      body: !responsable
          ? const Center(child: Text('Réservé au responsable.'))
          : BlocBuilder<BaseEssaiCubit, BaseEssaiState>(
              builder: (context, etat) => SafeArea(
                child: Center(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 1100),
                    padding: const EdgeInsets.all(16),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final t in TableEssai.values)
                                  ChoiceChip(
                                    label: Text(_tables[t]!.$1),
                                    selected: t == etat.table,
                                    shape: const StadiumBorder(),
                                    onSelected: (_) => context
                                        .read<BaseEssaiCubit>()
                                        .choisir(t),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              '${etat.lignes == null ? '' : '${etat.lignes!.length} lignes · '}'
                              'Atelier d’essai inventé, de février à mars 2026 · heures de Paris · lecture seule',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Expanded(
                              child: switch (etat) {
                                (erreur: final e?, lignes: _, table: _) =>
                                  Center(child: Text(e)),
                                (:final lignes?, :final table, erreur: _) =>
                                  _Table(
                                    // Une autre table repart du haut.
                                    key: ValueKey(table),
                                    colonnes: _tables[table]!.$2,
                                    lignes: lignes,
                                  ),
                                _ => const Center(
                                  child: CircularProgressIndicator(),
                                ),
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

/// Seules les lignes visibles sont construites : la plus longue table en a 2 584.
class _Table extends StatelessWidget {
  const _Table({super.key, required this.colonnes, required this.lignes});
  final List<_Colonne> colonnes;
  final List<Map<String, String>> lignes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget ligne(String Function(_Colonne) texte, TextStyle? style) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      child: Row(
        children: [
          for (final c in colonnes)
            Expanded(
              flex: c.$3,
              child: Text(
                texte(c),
                style: style,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, contraintes) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          // Sur téléphone, la table se fait défiler de côté.
          width: max(contraintes.maxWidth, colonnes.length * 115),
          child: Column(
            children: [
              ligne((c) => c.$2, theme.textTheme.titleSmall),
              const Divider(height: 1),
              Expanded(
                child: ListView.builder(
                  itemCount: lignes.length,
                  itemBuilder: (context, i) => DecoratedBox(
                    decoration: BoxDecoration(
                      color: i.isOdd
                          ? theme.colorScheme.onSurface.withValues(alpha: .04)
                          : null,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ligne(
                      (c) => _texte(c.$1, lignes[i][c.$1] ?? ''),
                      theme.textTheme.bodyMedium,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
