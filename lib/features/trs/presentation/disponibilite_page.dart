// Écran d'un quart : temps, disponibilité, performance, qualité et TRS.
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/presentation/verre.dart';
import 'disponibilite_cubit.dart';
import 'disponibilite_state.dart';

class DisponibilitePage extends StatelessWidget {
  const DisponibilitePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('TRS du quart'),
        flexibleSpace: const BarreVerre(),
      ),
      body: BlocBuilder<DisponibiliteCubit, DisponibiliteState>(
        builder: (context, state) => switch (state) {
          DisponibiliteChargement() => const Center(
            child: CircularProgressIndicator(),
          ),
          DisponibiliteErreur(:final message) => Center(child: Text(message)),
          DisponibilitePret(
            :final requis,
            :final marche,
            :final dixiemes,
            :final trs,
          ) =>
            ListView(
              padding:
                  const EdgeInsets.all(24) +
                  EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 12,
                          children: [
                            Text('Temps requis : ${requis.inMinutes} min'),
                            Text('Temps de marche : ${marche.inMinutes} min'),
                            Text('Disponibilité : ${_pourcentage(dixiemes)}'),
                            Text(
                              'Performance : ${_pourcentage(trs.performance)}',
                            ),
                            if (trs.performancePlafonnee)
                              const Text('Performance plafonnée à 100 %'),
                            Text('Qualité : ${_pourcentage(trs.qualite)}'),
                            Text(
                              'TRS : ${_pourcentage(trs.trs)}',
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
        },
      ),
    );
  }
}

String _pourcentage(int? dixiemes) => dixiemes == null
    ? 'non calculable'
    : '${dixiemes ~/ 10},${dixiemes % 10} %';
