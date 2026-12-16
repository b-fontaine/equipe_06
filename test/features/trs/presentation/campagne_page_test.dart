// L'application complète sur une base en mémoire : modifier un arrêt change le TRS à l'écran.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:projet_fil_rouge/app.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/core/di/injection.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/quart.dart';
import 'package:projet_fil_rouge/features/trs/presentation/formulaires_saisie.dart';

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

Future<void> remplir(WidgetTester tester, String champ, String valeur) =>
    tester.enterText(find.widgetWithText(TextFormField, champ), valeur);

void main() {
  testWidgets('modifier la durée d’un arrêt recalcule la disponibilité', (
    tester,
  ) async {
    await ouvrir(tester);
    expect(find.text('mardi 6 octobre 2026'), findsOneWidget);
    expect(find.text('93,8 %'), findsOneWidget);

    await tester.tap(find.byTooltip('Modifier l’arrêt'));
    await tester.pumpAndSettle();
    await remplir(tester, 'Heure de début (Paris)', '12:00');
    await remplir(tester, 'Durée (minutes)', '120');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();

    expect(find.text('93,8 %'), findsNothing);
    expect(find.text('75,0 %'), findsOneWidget);
    expect(find.text('requis 480 min, marche 360 min'), findsOneWidget);
  });

  testWidgets(
    'le texte cite les postes 1, 2 et 4 pour le changement de série',
    (tester) async {
      await ouvrir(tester);
      expect(
        find.textContaining(
          'postes 1 (approvisionnement), 2 (brasage) et 4 (vissage)',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('une saisie refusée garde le formulaire ouvert avec le motif', (
    tester,
  ) async {
    await ouvrir(tester);
    await tester.tap(find.text('Ajouter un arrêt'));
    await tester.pumpAndSettle();
    await remplir(tester, 'Heure de début (Paris)', '13:20');
    await remplir(tester, 'Durée (minutes)', '20');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.textContaining('en chevauche un autre'), findsOneWidget);
    expect(find.text('93,8 %'), findsOneWidget);
  });

  testWidgets('un nouveau quart s’affiche, prêt pour la saisie', (
    tester,
  ) async {
    await ouvrir(tester);
    await tester.tap(find.text('Nouveau quart'));
    await tester.pumpAndSettle();
    await remplir(tester, 'Date (JJ/MM/AAAA)', '31/10/2026');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.text('samedi 31 octobre 2026'), findsOneWidget);
    expect(find.text('Aucun arrêt saisi.'), findsOneWidget);
    expect(find.text('Aucune pièce déclarée.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('une heure saisie est cherchée dans le quart, nuit comprise', () {
    final nuit = Quart(
      debutUtc: DateTime.utc(2026, 10, 24, 20),
      finUtc: DateTime.utc(2026, 10, 25, 5),
    );
    expect(instantDansLeQuart(nuit, 23, 0), DateTime.utc(2026, 10, 24, 21));
    expect(instantDansLeQuart(nuit, 5, 30), DateTime.utc(2026, 10, 25, 4, 30));
    expect(instantDansLeQuart(nuit, 12, 0), isNull);
  });
}
