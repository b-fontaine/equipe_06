// Racine de l'interface : thème, cubits partagés et page d'accueil.
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/di/injection.dart';
import 'core/presentation/role_cubit.dart';
import 'core/presentation/theme_app.dart';
import 'features/jets/presentation/jets_cubit.dart';
import 'features/jets/presentation/jets_page.dart';
import 'features/trs/presentation/disponibilite_cubit.dart';
import 'features/trs/presentation/disponibilite_page.dart';
import 'features/trs/presentation/trs_page.dart';

class App extends StatelessWidget {
  const App({super.key, this.accueilTrs = false});

  /// Le site ouvre le tableau de bord TRS ; les tests gardent la page des jets.
  final bool accueilTrs;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<RoleCubit>()),
        BlocProvider(create: (_) => sl<JetsCubit>()..charger()),
      ],
      child: MaterialApp(
        title: 'Projet fil rouge',
        // Thème clair et sombre (fiche de style) ; le sombre suit le réglage du système.
        theme: themeClair(),
        darkTheme: themeSombre(),
        themeMode: ThemeMode.system,
        // Libellés internes de Material (boutons, infobulles, dates) en français.
        locale: const Locale('fr', 'FR'),
        supportedLocales: const [Locale('fr', 'FR')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: accueilTrs ? const TrsPage() : const JetsPage(),
        routes: {
          '/disponibilite': (_) => BlocProvider(
            create: (_) => sl<DisponibiliteCubit>()..charger(),
            child: const DisponibilitePage(),
          ),
        },
      ),
    );
  }
}
