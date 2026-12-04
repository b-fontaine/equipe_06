// Écran des jets : lancer un dé, voir réussite ou échec, consulter et vider l'historique.
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/presentation/selecteur_de_role.dart';
import '../domain/entities/jet.dart';
import 'jets_cubit.dart';
import 'jets_state.dart';

class JetsPage extends StatelessWidget {
  const JetsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Jets de dé'),
        actions: const [
          Padding(padding: .symmetric(horizontal: 8), child: SelecteurDeRole()),
        ],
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

class _Contenu extends StatelessWidget {
  const _Contenu(this.state);

  final JetsPret state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<JetsCubit>();
    final theme = Theme.of(context);
    final dernier = state.dernierJet;
    return Center(
      child: SingleChildScrollView(
        padding: const .all(16),
        child: ConstrainedBox(
          // Une colonne étroite se lit mieux sur un grand écran.
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            crossAxisAlignment: .stretch,
            children: [
              Card(
                child: Padding(
                  padding: const .all(20),
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      Text(
                        'Degré de difficulté : ${JetsCubit.ddDemonstration}',
                        style: theme.textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 16),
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
              ),
              if (dernier != null) ...[
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const .all(20),
                    child: Text(
                      'Dernier jet : ${dernier.valeur} · ${_verdict(dernier)}',
                      key: const Key('dernier_jet'),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: _couleur(dernier),
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Text('Historique', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              if (state.historique.isEmpty)
                Padding(
                  padding: const .all(24),
                  child: Column(
                    children: [
                      Icon(
                        Icons.casino_outlined,
                        size: 48,
                        color: theme.colorScheme.outline,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Aucun jet enregistré.',
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              else
                Card(
                  child: Column(
                    children: [
                      for (final jet in state.historique)
                        ListTile(
                          title: Text('${jet.valeur} contre ${jet.dd}'),
                          trailing: Text(
                            _verdict(jet),
                            style: TextStyle(color: _couleur(jet)),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _verdict(Jet jet) => jet.reussi ? 'Réussite' : 'Échec';

  // Vert pour une réussite, rouge pour un échec : le sens se lit d'un coup d'œil.
  Color _couleur(Jet jet) =>
      jet.reussi ? Colors.green.shade700 : Colors.red.shade700;
}
