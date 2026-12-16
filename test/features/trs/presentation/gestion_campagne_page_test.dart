// S1 : l'écran de gestion crée un poste et affiche le motif d'un refus (suppression d'un poste lié à des quarts).
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:projet_fil_rouge/app.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/core/di/injection.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/core/presentation/role_cubit.dart';
import 'package:projet_fil_rouge/features/trs/presentation/campagne_page.dart';

/// Laisse la base drift finir : elle travaille hors du temps simulé des tests de widgets.
Future<void> attendre(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 40)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  setUp(() async {
    await sl.reset();
    configurerDependances(base: BaseDeDonnees(NativeDatabase.memory()));
    sl<UtilisateurCourantSimule>().role = Role.responsable;
  });
  tearDown(sl.reset);

  testWidgets('créer un poste depuis la gestion l’ajoute à la liste', (
    tester,
  ) async {
    await tester.pumpWidget(const App(accueilTrs: true));
    await attendre(tester);
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .pushNamed('/gestion');
    await attendre(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'Nouveau poste'));
    await attendre(tester);
    final champs = find.byType(TextField);
    await tester.enterText(champs.at(0), 'P9');
    await tester.enterText(champs.at(1), 'Contrôle final');
    await tester.enterText(champs.at(2), 'Station de test');
    await tester.tap(find.text('Enregistrer'));
    await attendre(tester);

    expect(find.textContaining('P9 · Contrôle final'), findsOneWidget);
  });

  testWidgets('un poste créé dans la gestion apparaît au retour à l’accueil', (
    tester,
  ) async {
    await tester.pumpWidget(const App(accueilTrs: true));
    await attendre(tester);
    await tester.tap(find.byTooltip('Gestion des données'));
    await attendre(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'Nouveau poste'));
    await attendre(tester);
    final champs = find.byType(TextField);
    await tester.enterText(champs.at(0), 'P9');
    await tester.enterText(champs.at(1), 'Contrôle final');
    await tester.tap(find.text('Enregistrer'));
    await attendre(tester);
    await tester.tap(find.byType(BackButton));
    await attendre(tester);

    // Puce « Poste » de l'accueil, absente de l'écran de gestion.
    expect(find.text('7 · Contrôle final'), findsOneWidget);
  });

  testWidgets('les quarts du jour choisi sont affichés en heure de Paris', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 6000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(const App(accueilTrs: true));
    await attendre(tester);
    await tester.tap(find.byTooltip('Gestion des données'));
    await attendre(tester);

    // 6 octobre : 3 quarts sur chacun des 6 postes.
    expect(find.byType(ExpansionTile), findsNWidgets(18));
    expect(find.text('P1 · 06:00 à 14:00'), findsOneWidget);
  });

  testWidgets('l’opérateur ne voit ni le bouton ni l’écran de gestion', (
    tester,
  ) async {
    await tester.pumpWidget(const App(accueilTrs: true));
    await attendre(tester);
    tester
        .element(find.byType(CampagnePage))
        .read<RoleCubit>()
        .choisir(Role.operateur);
    await attendre(tester);
    expect(find.byTooltip('Gestion des données'), findsNothing);

    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .pushNamed('/gestion');
    await attendre(tester);

    expect(find.text('Réservé au responsable.'), findsOneWidget);
    expect(find.text('Nouveau poste'), findsNothing);
  });
}
