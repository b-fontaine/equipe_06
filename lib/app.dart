// Racine de l'interface : thème, cubits partagés et page d'accueil.
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/di/injection.dart';
import 'core/domain/roles/role.dart';
import 'core/domain/roles/utilisateur_courant.dart';
import 'core/presentation/role_cubit.dart';
import 'core/presentation/theme_app.dart';
import 'core/presentation/verre.dart';
import 'features/jets/presentation/jets_cubit.dart';
import 'features/jets/presentation/jets_page.dart';
import 'features/trs/presentation/base_essai_cubit.dart';
import 'features/trs/presentation/base_essai_page.dart';
import 'features/trs/domain/repositories/base_essai.dart';
import 'features/trs/presentation/campagne_cubit.dart';
import 'features/trs/presentation/campagne_page.dart';
import 'features/trs/presentation/gestion_campagne_page.dart';
import 'features/trs/presentation/disponibilite_page.dart';

class App extends StatelessWidget {
  const App({super.key, this.accueilTrs = false});

  /// `true` : le tableau de bord TRS, seul affichage du site. `false` : l'exemple `jets`, pour ses tests et `EXEMPLE_JETS`.
  final bool accueilTrs;

  @override
  Widget build(BuildContext context) {
    // L'accueil TRS démarre en responsable ; l'exemple jets garde le rôle de départ de l'utilisateur simulé.
    if (accueilTrs) sl<UtilisateurCourantSimule>().role = Role.responsable;
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<RoleCubit>()),
        BlocProvider(create: (_) => sl<JetsCubit>()..charger()),
      ],
      child: MaterialApp(
        title: 'TRS de la ligne 4',
        // Thème clair et sombre (fiche de style) ; le sombre suit le réglage du système.
        theme: themeClair(),
        darkTheme: themeSombre(),
        themeMode: ThemeMode.system,
        builder: (context, page) => FondAmbiance(child: page!),
        // Libellés internes de Material (boutons, infobulles, dates) en français.
        locale: const Locale('fr', 'FR'),
        supportedLocales: const [Locale('fr', 'FR')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: accueilTrs
            ? BlocProvider(
                create: (_) => sl<CampagneCubit>()..charger(),
                child: const CampagnePage(),
              )
            : const JetsPage(),
        routes: {
          // Gestion (S1) : partage le cubit de l'accueil, pour qu'il soit à jour au retour.
          // Sans argument (adresse ouverte directement), l'écran a le sien.
          '/gestion': (context) {
            final cubit = ModalRoute.of(context)?.settings.arguments;
            const page = GestionCampagnePage();
            return cubit is CampagneCubit
                ? BlocProvider.value(value: cubit, child: page)
                : BlocProvider(
                    create: (_) => sl<CampagneCubit>()..charger(),
                    child: page,
                  );
          },
          '/base': (_) => BlocProvider(
            create: (_) => sl<BaseEssaiCubit>()..choisir(TableEssai.trs),
            child: const BaseEssaiPage(),
          ),
          '/disponibilite': (context) {
            final quartId = ModalRoute.of(context)?.settings.arguments;
            return BlocProvider(
              create: (_) =>
                  disponibilitePourQuart(quartId is int ? quartId : null)
                    ..charger(),
              child: const DisponibilitePage(),
            );
          },
        },
      ),
    );
  }
}
