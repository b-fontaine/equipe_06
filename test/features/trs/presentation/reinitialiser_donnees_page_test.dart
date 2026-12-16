// Le bouton « Réinitialiser les données » : confirmation, retour au départ, responsable seul.
import 'package:drift/native.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:projet_fil_rouge/app.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/core/di/injection.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/presentation/role_cubit.dart';
import 'package:projet_fil_rouge/features/trs/presentation/campagne_page.dart';

void main() {
  const bouton = 'Réinitialiser les données';

  Future<void> ouvrir(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1366, 4000);
    addTearDown(tester.view.reset);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await sl.reset();
    configurerDependances(base: BaseDeDonnees(NativeDatabase.memory()));
    addTearDown(sl.reset);
    await tester.pumpWidget(const App(accueilTrs: true));
    await tester.pumpAndSettle();
  }

  /// Supprime la panne du 6 octobre au matin : la disponibilité passe de 93,8 à 100 %.
  Future<void> supprimerLaPanne(WidgetTester tester) async {
    expect(find.text('93,8 %'), findsOneWidget);
    await tester.tap(find.byTooltip('Supprimer l’arrêt'));
    await tester.pumpAndSettle();
    expect(find.text('93,8 %'), findsNothing);
  }

  testWidgets('confirmer remet les données et l’affichage de départ', (
    tester,
  ) async {
    await ouvrir(tester);
    await supprimerLaPanne(tester);
    await tester.tap(find.byTooltip('Jour suivant'));
    await tester.pumpAndSettle();

    await tester.tap(find.text(bouton));
    await tester.pumpAndSettle();
    expect(find.textContaining('définitivement'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Réinitialiser'));
    await tester.pumpAndSettle();

    expect(find.text('Données réinitialisées.'), findsOneWidget);
    expect(find.text('mardi 6 octobre 2026'), findsOneWidget);
    expect(find.text('93,8 %'), findsOneWidget);
  });

  testWidgets('annuler garde les modifications', (tester) async {
    await ouvrir(tester);
    await supprimerLaPanne(tester);

    await tester.tap(find.text(bouton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();

    expect(find.text('93,8 %'), findsNothing);
    expect(find.text('Données réinitialisées.'), findsNothing);
  });

  testWidgets('l’opérateur ne voit pas le bouton', (tester) async {
    await ouvrir(tester);
    expect(find.text(bouton), findsOneWidget);
    tester
        .element(find.byType(CampagnePage))
        .read<RoleCubit>()
        .choisir(Role.operateur);
    await tester.pumpAndSettle();
    expect(find.text(bouton), findsNothing);
  });
}
