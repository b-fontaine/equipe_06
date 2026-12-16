// La disponibilité d'un quart ouverte depuis le tableau de bord est lue en base,
// et affiche les mêmes chiffres que le tableau ; un quart absent donne une erreur.
import 'dart:ui';

import 'package:bloc_test/bloc_test.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/app.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/core/di/injection.dart';
import 'package:projet_fil_rouge/features/trs/data/quarts_repository_drift.dart';
import 'package:projet_fil_rouge/features/trs/domain/usecases/consulter_disponibilite.dart';
import 'package:projet_fil_rouge/features/trs/presentation/disponibilite_cubit.dart';
import 'package:projet_fil_rouge/features/trs/presentation/disponibilite_state.dart';

void main() {
  testWidgets(
    'le quart affiché au tableau de bord s’ouvre avec sa disponibilité lue en base',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1366, 4000);
      addTearDown(tester.view.reset);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await sl.reset();
      configurerDependances(base: BaseDeDonnees(NativeDatabase.memory()));
      addTearDown(sl.reset);
      await tester.pumpWidget(const App(accueilTrs: true));
      await tester.pumpAndSettle();

      // Même quart que le tableau : 6 octobre, poste 1, matin (480 min requises, 450 min de marche).
      expect(find.text('93,8 %'), findsOneWidget);
      await tester.tap(find.text('Disponibilité du quart'));
      await tester.pumpAndSettle();

      expect(find.text('Temps requis : 480 min'), findsOneWidget);
      expect(find.text('Temps de marche : 450 min'), findsOneWidget);
      expect(find.text('Disponibilité : 93,8 %'), findsOneWidget);
    },
  );

  blocTest<DisponibiliteCubit, DisponibiliteState>(
    'un quart introuvable affiche une erreur, sans bloquer l’écran',
    build: () => DisponibiliteCubit(
      consulterDisponibilite: ConsulterDisponibilite(
        QuartsRepositoryDrift(
          BaseDeDonnees(NativeDatabase.memory()),
          quartId: 999,
        ),
      ),
    ),
    act: (cubit) => cubit.charger(),
    expect: () => [const DisponibiliteChargement(), isA<DisponibiliteErreur>()],
  );
}
