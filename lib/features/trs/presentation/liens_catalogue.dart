// Lien entre les machines de la ligne 4 et le catalogue 3D (web/catalogue-machines-3d/).
import 'package:material_ui/material_ui.dart';

import '../../../core/presentation/ouvrir_lien.dart';
import 'modeles_vue.dart';

const _catalogue = 'catalogue-machines-3d/index.html';

/// Fiche du catalogue la plus proche de la machine de chaque poste (docs/usine_fictive.md).
const fichesLigne4 = {
  1: (id: 'M-65', nom: 'AGV / AMR (Robot mobile autonome de transfert)'),
  2: (id: 'M-31', nom: "Machine de soudage laser / faisceau d'électrons"),
  3: (id: 'M-54', nom: 'Scanner optique 3D à lumière structurée'),
  4: (
    id: 'M-64',
    nom: 'Robot collaboratif (Cobot) de chargement / palettisation',
  ),
  5: (id: 'M-63', nom: "Machine d'essais mécaniques universelle"),
  6: (id: 'M-17', nom: 'Machine de marquage / micro-usinage laser'),
};

class LiensCatalogue extends StatelessWidget {
  const LiensCatalogue({
    super.key,
    required this.machines,
    this.ouvrir = ouvrirLien,
  });

  final List<MachineVue> machines;
  final ValueChanged<String> ouvrir;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Catalogue 3D des machines', style: theme.textTheme.titleMedium),
        Text(
          'Modèle le plus proche pour chaque poste, à titre d’illustration.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final m in machines)
              if (fichesLigne4[m.numero] case final fiche?)
                Tooltip(
                  message: fiche.nom,
                  child: OutlinedButton(
                    onPressed: () => ouvrir('$_catalogue#${fiche.id}'),
                    child: Text('${m.nomCourt} · ${fiche.id}'),
                  ),
                ),
            FilledButton(
              onPressed: () => ouvrir(_catalogue),
              child: const Text('Voir les 65 machines'),
            ),
          ],
        ),
      ],
    );
  }
}
