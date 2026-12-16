// Écran d'accueil : le tableau de bord TRS, calculé sur la campagne enregistrée, et la saisie.
import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/heure_de_paris.dart';
import '../domain/entities/arret.dart';
import '../domain/entities/campagne.dart';
import '../domain/entities/declaration.dart';
import '../domain/usecases/importer_declarations.dart';
import 'campagne_cubit.dart';
import 'campagne_state.dart';
import 'formulaires_saisie.dart';
import 'trs_page.dart';
import 'vue_campagne.dart';

class CampagnePage extends StatelessWidget {
  const CampagnePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('TRS de la ligne 4')),
      body: BlocBuilder<CampagneCubit, CampagneState>(
        builder: (context, etat) => switch (etat) {
          CampagneChargement() => const Center(
            child: CircularProgressIndicator(),
          ),
          CampagneErreur(:final message) => Center(child: Text(message)),
          CampagnePret() => _Contenu(etat),
        },
      ),
    );
  }
}

class _Contenu extends StatelessWidget {
  const _Contenu(this.etat);
  final CampagnePret etat;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CampagneCubit>();
    final quarts = quartsDuJour(etat.campagne, etat.jour);
    final entete = _Choix(etat);
    if (quarts.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(32),
        children: [
          entete,
          const SizedBox(height: 24),
          const Text('Aucun quart ce jour-là.', textAlign: TextAlign.center),
        ],
      );
    }
    return TableauTrs(
      donnees: donneesDuTableau(etat),
      choisi: rangDuQuart(etat, quarts),
      surQuart: (i) => cubit.choisirQuart(quarts[i].debutUtc),
      surRegulariser: (panne) {
        for (final fiche in etat.campagne.fiches) {
          for (final arret in fiche.arrets) {
            if (arret.id == panne.arretId) {
              saisirTicket(context, cubit, fiche, arret);
              return;
            }
          }
        }
      },
      entete: entete,
      saisie: switch (ficheChoisie(etat)) {
        null => null,
        final fiche => _Saisie(etat.campagne, fiche),
      },
    );
  }
}

/// Choix du jour et du poste, création et import.
class _Choix extends StatelessWidget {
  const _Choix(this.etat);
  final CampagnePret etat;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CampagneCubit>();
    final theme = Theme.of(context);
    final CampagnePret(:campagne, :jour, :posteId) = etat;
    final jours = [
      for (final f in [campagne.fiches.first, campagne.fiches.last])
        DateUtils.dateOnly(versParis(f.quart.debutUtc)),
    ];
    Future<void> choisirDate() async {
      final choix = await showDatePicker(
        context: context,
        initialDate: jour,
        firstDate: jours.first,
        lastDate: jours.last,
      );
      if (choix != null) {
        cubit.choisirJour(DateTime.utc(choix.year, choix.month, choix.day));
      }
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                IconButton(
                  tooltip: 'Jour précédent',
                  onPressed: DateUtils.isSameDay(jour, jours.first)
                      ? null
                      : () => cubit.choisirJour(
                          jour.subtract(const Duration(days: 1)),
                        ),
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                OutlinedButton.icon(
                  onPressed: choisirDate,
                  icon: const Icon(Icons.calendar_month_rounded),
                  label: Text(
                    MaterialLocalizations.of(context).formatFullDate(jour),
                  ),
                ),
                IconButton(
                  tooltip: 'Jour suivant',
                  onPressed: DateUtils.isSameDay(jour, jours.last)
                      ? null
                      : () => cubit.choisirJour(
                          jour.add(const Duration(days: 1)),
                        ),
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
                FilledButton.icon(
                  onPressed: () => _importer(context, cubit),
                  icon: const Icon(Icons.upload_file_rounded),
                  label: const Text('Importer un CSV'),
                ),
                OutlinedButton.icon(
                  onPressed: () =>
                      saisirQuart(context, cubit, campagne, posteId),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Nouveau quart'),
                ),
                OutlinedButton.icon(
                  onPressed: () => saisirOrdre(context, cubit),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Nouvel OF'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                Text('Poste', style: theme.textTheme.titleMedium),
                for (final p in campagne.postes)
                  ChoiceChip(
                    label: Text('${p.id} · ${p.nom}'),
                    selected: p.id == posteId,
                    shape: const StadiumBorder(),
                    onSelected: (_) => cubit.choisirPoste(p.id),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _importer(BuildContext context, CampagneCubit cubit) async {
  final fichier = await FilePicker.pickFile(
    type: FileType.custom,
    allowedExtensions: ['csv'],
  );
  if (fichier == null) return;
  final contenu = utf8.decode(
    await fichier.xFile.readAsBytes(),
    allowMalformed: true,
  );
  final (:rapport, :motif) = await cubit.importer(contenu);
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(rapport == null ? 'Fichier refusé' : 'Import terminé'),
      content: SingleChildScrollView(child: _Rapport(rapport, motif)),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Fermer'),
        ),
      ],
    ),
  );
}

class _Rapport extends StatelessWidget {
  const _Rapport(this.rapport, this.motif);
  final RapportImport? rapport;
  final String? motif;

  @override
  Widget build(BuildContext context) {
    final r = rapport;
    if (r == null) return Text(motif ?? 'Le fichier n’a pas pu être lu.');
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Lignes importées : ${r.importees}'),
        Text('Lignes rejetées : ${r.rejets.length}'),
        const SizedBox(height: 8),
        for (final rejet in r.rejets)
          Text('Ligne ${rejet.ligne} : ${rejet.motif.code}'),
      ],
    );
  }
}

/// Arrêts et pièces du quart choisi : c'est ici qu'on modifie une durée d'arrêt.
class _Saisie extends StatelessWidget {
  const _Saisie(this.campagne, this.fiche);
  final Campagne campagne;
  final FicheQuart fiche;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CampagneCubit>();
    final theme = Theme.of(context);
    final ordres = {for (final o in campagne.ordres) o.id: o};

    Future<void> supprimer(Arret arret) async {
      final messager = ScaffoldMessenger.of(context);
      final motif = await cubit.supprimerArret(arret.id!);
      messager.showSnackBar(
        SnackBar(content: Text(motif ?? 'Arrêt supprimé.')),
      );
    }

    Widget ligneArret(Arret a) => ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        '${libelleCategorie(a.categorie)} · '
        '${a.finUtc.difference(a.debutUtc).inMinutes} min',
      ),
      subtitle: Text(
        [
          '${heureDeParis(a.debutUtc)} à ${heureDeParis(a.finUtc)}',
          if (decalageDeParis(a.debutUtc) != decalageDeParis(a.finUtc))
            'changement d’heure',
          ?a.ticketGmao,
          if (a.commentaire.isNotEmpty) a.commentaire,
        ].join(' · '),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Modifier l’arrêt',
            onPressed: () => saisirArret(context, cubit, fiche, a),
            icon: const Icon(Icons.edit_rounded),
          ),
          IconButton(
            tooltip: 'Supprimer l’arrêt',
            onPressed: () => supprimer(a),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
    );

    Widget ligneDeclaration(Declaration d) => ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        '${ordres[d.ordreId]!.numero} · ${d.piecesProduites} produites',
      ),
      subtitle: Text(
        '${d.piecesRebutees} rebutées · ${ordres[d.ordreId]!.produit} · '
        'cycle ${d.tempsCycleIdealS} s',
      ),
      trailing: IconButton(
        tooltip: 'Corriger la déclaration',
        onPressed: () => saisirDeclaration(context, cubit, campagne, fiche, d),
        icon: const Icon(Icons.edit_rounded),
      ),
    );

    final arrets = _Bloc(
      titre: 'Arrêts du quart',
      vide: 'Aucun arrêt saisi.',
      bouton: 'Ajouter un arrêt',
      surAjout: () => saisirArret(context, cubit, fiche),
      lignes: [for (final a in fiche.arrets) ligneArret(a)],
    );
    final pieces = _Bloc(
      titre: 'Pièces du quart',
      vide: 'Aucune pièce déclarée.',
      bouton: 'Déclarer des pièces',
      surAjout: () => saisirDeclaration(context, cubit, campagne, fiche),
      lignes: [for (final d in fiche.declarations) ligneDeclaration(d)],
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Saisie du quart', style: theme.textTheme.titleLarge),
            Text(
              'Tout est recalculé aussitôt. Une panne plus longue baisse la disponibilité '
              'et change le Pareto ; le TRS ne bouge que si les pièces ou un arrêt '
              'planifié changent, ou si la performance atteint 100 %.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, contraintes) => contraintes.maxWidth >= 700
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: arrets),
                        const SizedBox(width: 32),
                        Expanded(child: pieces),
                      ],
                    )
                  : Column(
                      children: [arrets, const SizedBox(height: 24), pieces],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bloc extends StatelessWidget {
  const _Bloc({
    required this.titre,
    required this.vide,
    required this.bouton,
    required this.surAjout,
    required this.lignes,
  });

  final String titre, vide, bouton;
  final VoidCallback surAjout;
  final List<Widget> lignes;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(titre, style: Theme.of(context).textTheme.titleMedium),
      if (lignes.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(vide),
        ),
      ...lignes,
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed: surAjout,
        icon: const Icon(Icons.add_rounded),
        label: Text(bouton),
      ),
    ],
  );
}
