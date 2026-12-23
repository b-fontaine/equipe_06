// L'application complète sur une base en mémoire : modifier un arrêt change le TRS à l'écran.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:projet_fil_rouge/app.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/core/di/injection.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/arret.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/quart.dart';
import 'package:projet_fil_rouge/features/trs/presentation/campagne_cubit.dart';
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

  testWidgets('l’opérateur peut choisir le poste déjà affiché', (tester) async {
    await ouvrir(tester);
    await tester.tap(find.text('Opérateur'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Choisissez votre poste'), findsOneWidget);

    await tester.tap(find.byType(DropdownButton<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('P1 · Approvisionnement').last);
    await tester.pumpAndSettle();

    expect(find.textContaining('Choisissez votre poste'), findsNothing);
    expect(find.text('93,8 %'), findsOneWidget);
  });

  testWidgets('toucher une machine choisit son poste', (tester) async {
    await ouvrir(tester);
    await tester.tap(find.text('Îlot de brasage sélectif'));
    await tester.pumpAndSettle();
    expect(find.text('93,8 %'), findsNothing);
    expect(find.text('Ligne 4 : les 6 machines'), findsOneWidget);
  });

  testWidgets('l’opérateur choisit sa machine et ne voit ensuite qu’elle', (
    tester,
  ) async {
    await ouvrir(tester);
    await tester.tap(find.text('Opérateur'));
    await tester.pumpAndSettle();
    expect(find.textContaining('%'), findsNothing);

    await tester.tap(find.text('Îlot de brasage sélectif'));
    await tester.pumpAndSettle();
    expect(find.text('Votre machine'), findsOneWidget);
    expect(find.text('Station de vision'), findsNothing);
    expect(find.text('n.c.'), findsNothing);
  });

  testWidgets(
    'le responsable consulte la base, l’opérateur n’a pas le bouton',
    (tester) async {
      await ouvrir(tester);
      await tester.tap(find.text('Base de données'));
      await tester.pumpAndSettle();
      expect(find.textContaining('738 lignes'), findsOneWidget);
      expect(find.text('02/02/2026 06:00'), findsWidgets);
      await tester.tap(find.text('Arrêts'));
      await tester.pumpAndSettle();
      expect(find.textContaining('2584 lignes'), findsOneWidget);
      expect(find.text('Bobine à recharger'), findsWidgets);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Opérateur'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Îlot de brasage sélectif'));
      await tester.pumpAndSettle();
      expect(find.text('Base de données'), findsNothing);
    },
  );

  // Étapes 3 à 9 de docs/SCENARIO_DEMONSTRATION.md ; le choix du fichier, qui ouvre une
  // fenêtre du navigateur, reste à essayer à la main.
  testWidgets('la démonstration de la soutenance, à l’écran', (tester) async {
    Future<void> toucher(Finder cible) async {
      await tester.tap(cible);
      await tester.pumpAndSettle();
    }

    Future<void> ajouter(String categorie, String debut, String minutes) async {
      await toucher(find.text('Ajouter un arrêt'));
      await toucher(find.byType(DropdownButtonFormField<CategorieArret>));
      await toucher(find.text(categorie).last);
      await remplir(tester, 'Heure de début (Paris)', debut);
      await remplir(tester, 'Durée (minutes)', minutes);
      await toucher(find.text('Enregistrer'));
    }

    Future<void> allongerLaPanne(String minutes) async {
      await toucher(find.byTooltip('Modifier l’arrêt').first);
      await remplir(tester, 'Durée (minutes)', minutes);
      await toucher(find.text('Enregistrer'));
    }

    await ouvrir(tester);
    await tester
        .element(find.text('Importer un CSV'))
        .read<CampagneCubit>()
        .importer(
          File('docs/exemples/declarations_nuit_24_octobre.csv')
              .readAsStringSync(),
        );
    await tester.pumpAndSettle();
    for (var jour = 6; jour < 24; jour++) {
      await toucher(find.byTooltip('Jour suivant'));
    }
    await toucher(find.widgetWithText(ChoiceChip, '2 · Brasage'));
    await toucher(find.widgetWithText(ChoiceChip, 'Nuit'));
    expect(find.text('samedi 24 octobre 2026'), findsOneWidget);
    expect(find.textContaining('ce quart dure 540 min'), findsOneWidget);
    expect(find.text('64,0 %'), findsWidgets);

    await ajouter('Panne', '23:00', '115');
    await ajouter('Pause (planifié)', '04:00', '30');
    await ajouter('Changement de série', '05:00', '20');
    for (final valeur in ['73,5 %', '99,6 %', '92,5 %', '67,7 %']) {
      expect(find.text(valeur), findsWidgets, reason: valeur);
    }

    await allongerLaPanne('150');
    for (final valeur in ['66,7 %', '100,0 %', '92,5 %', '61,7 %']) {
      expect(find.text(valeur), findsWidgets, reason: valeur);
    }
    expect(find.text('67,7 %'), findsNothing);
    expect(find.text('Plafonnée à 100 %'), findsOneWidget);

    // 23:00 + 360 min touche la pause de 04:00 ; une minute de plus est refusée.
    await allongerLaPanne('361');
    expect(find.textContaining('en chevauche un autre'), findsOneWidget);
    await toucher(find.text('Annuler'));
    expect(find.text('61,7 %'), findsWidgets);

    await toucher(find.text('Opérateur'));
    await toucher(find.byType(DropdownButton<int>));
    await toucher(find.text('P2 · Brasage').last);
    expect(find.text('61,7 %'), findsWidgets);
    expect(find.text('Ajouter un arrêt'), findsOneWidget);
    expect(find.text('Importer un CSV'), findsNothing);
    expect(find.byTooltip('Modifier l’arrêt'), findsNothing);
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
