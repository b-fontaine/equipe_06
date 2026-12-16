// Sélecteur de rôle affiché dans la barre de titre (démonstration, pas une connexion).
// Par défaut, les deux rôles de l'exemple jets ; un autre écran donne les siens.
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/roles/role.dart';
import 'role_cubit.dart';

class SelecteurDeRole extends StatelessWidget {
  const SelecteurDeRole({
    super.key,
    this.roles = const [Role.meneur, Role.joueur],
  });

  final List<Role> roles;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RoleCubit, Role>(
      builder: (context, role) => SegmentedButton<Role>(
        segments: [
          for (final r in roles)
            ButtonSegment(value: r, label: Text(r.libelle)),
        ],
        selected: {role},
        onSelectionChanged: (choix) =>
            context.read<RoleCubit>().choisir(choix.single),
      ),
    );
  }
}
