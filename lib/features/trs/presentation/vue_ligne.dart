// La ligne 4 et ses machines : scène 3D sur grand écran, photos des mêmes machines sinon.
import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import 'machines_3d.dart';
import 'modeles_vue.dart';
import 'scene_ligne.dart';
import 'widgets_animes.dart';

class VueLigne extends StatefulWidget {
  const VueLigne({
    super.key,
    required this.machines,
    this.valeurs,
    this.choisie,
    this.surMachine,
  });

  final List<MachineVue> machines;

  /// TRS de chaque machine, en dixièmes de point ; nul pour ne montrer aucun TRS.
  final List<int?>? valeurs;

  /// Numéro du poste affiché dans le reste du tableau.
  final int? choisie;
  final ValueChanged<int>? surMachine;

  @override
  State<VueLigne> createState() => _VueLigneState();
}

class _VueLigneState extends State<VueLigne> {
  bool _prete = false;
  final _glisse = ValueNotifier(Offset.zero);

  @override
  void dispose() {
    _glisse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final VueLigne(:machines, :valeurs, :choisie, :surMachine) = widget;
    Widget poste(int i, {bool photo = true, double hauteur = 110}) => _Poste(
      machine: machines[i],
      trs: switch (valeurs?[i]) {
        _ when valeurs == null => null,
        null => 'n.c.',
        final valeur => formaterPourcent(valeur),
      },
      choisi: machines[i].numero == choisie,
      photo: photo,
      hauteur: hauteur,
      surTap: surMachine == null ? null : () => surMachine(machines[i].numero),
    );

    return LayoutBuilder(
      builder: (context, contraintes) {
        final largeur = contraintes.maxWidth;
        final seule = machines.length == 1;
        final hauteur = seule ? 340.0 : 230.0;
        // Petit écran : des photos, sauf pour une machine seule, assez légère à afficher en 3D.
        if (largeur < 780 && !seule) {
          final colonnes = largeur < 480 ? 2 : 3;
          return Wrap(
            children: [
              for (var i = 0; i < machines.length; i++)
                SizedBox(width: largeur / colonnes, child: poste(i)),
            ],
          );
        }
        final scene = sceneLigne(
          etat: jsonEncode({
            'postes': [
              for (var i = 0; i < machines.length; i++)
                {
                  'id': fichesLigne4[machines[i].numero]?.id,
                  'trs': valeurs?[i],
                },
            ],
            'choisi': machines.indexWhere((m) => m.numero == choisie),
            'sombre': Theme.of(context).brightness == Brightness.dark,
          }),
          glisse: _glisse,
          surPrete: () => setState(() => _prete = true),
        );
        return Center(
          child: ConstrainedBox(
            // Un opérateur ne voit que son poste : sa machine est plus grande.
            constraints: BoxConstraints(
              maxWidth: seule ? 520 : machines.length * 260,
            ),
            child: Column(
              children: [
                Stack(
                  children: [
                    if (scene != null)
                      Positioned(
                        left: 0,
                        right: 0,
                        top: 0,
                        height: hauteur,
                        child: ExcludeSemantics(child: scene),
                      ),
                    Row(
                      children: [
                        for (var i = 0; i < machines.length; i++)
                          Expanded(
                            child: _Tournant(
                              glisse: _prete && machines[i].numero == choisie
                                  ? _glisse
                                  : null,
                              child: poste(i, photo: !_prete, hauteur: hauteur),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
                if (scene != null && choisie != null)
                  // Place réservée dès le départ : rien ne bouge quand la 3D arrive.
                  Opacity(
                    opacity: _prete ? 1 : 0,
                    child: Text(
                      seule ? 'Faites glisser la machine pour la tourner.' : 'Faites glisser la machine choisie pour la tourner.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Transmet le glissement de la souris ou du doigt à la scène 3D, qui tourne la machine.
class _Tournant extends StatelessWidget {
  const _Tournant({required this.glisse, required this.child});

  /// Nul : la machine ne se tourne pas.
  final ValueNotifier<Offset>? glisse;
  final Widget child;

  @override
  Widget build(BuildContext context) => MouseRegion(
    cursor: glisse == null ? MouseCursor.defer : SystemMouseCursors.grab,
    child: GestureDetector(
      onPanUpdate: glisse == null ? null : (d) => glisse!.value += d.delta,
      child: child,
    ),
  );
}

class _Poste extends StatelessWidget {
  const _Poste({
    required this.machine,
    required this.trs,
    required this.choisi,
    required this.photo,
    required this.hauteur,
    required this.surTap,
  });

  final MachineVue machine;
  final String? trs;
  final bool choisi, photo;
  final double hauteur;
  final VoidCallback? surTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fiche = fichesLigne4[machine.numero];
    Widget ajuste(Widget enfant) =>
        FittedBox(fit: BoxFit.scaleDown, child: enfant);
    return Semantics(
      button: surTap != null,
      selected: choisi,
      child: InkWell(
        onTap: surTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 0, 6, 12),
          child: Column(
            children: [
              SizedBox(
                height: hauteur,
                child: AnimatedOpacity(
                  opacity: photo ? 1 : 0,
                  duration: const Duration(milliseconds: 400),
                  child: fiche == null
                      ? null
                      : Image.asset(
                          'assets/machines/${fiche.id}.webp',
                          excludeFromSemantics: true,
                        ),
                ),
              ),
              if (trs != null)
                ajuste(
                  Text(
                    trs!,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: choisi ? theme.colorScheme.primary : null,
                    ),
                  ),
                ),
              const SizedBox(height: 2),
              ajuste(Text(machine.nomCourt, style: theme.textTheme.titleSmall)),
              Text(
                machine.machine,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
