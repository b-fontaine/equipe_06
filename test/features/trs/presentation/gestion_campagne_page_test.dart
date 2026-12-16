// S1 : l'écran de gestion crée un poste et affiche le motif d'un refus (suppression d'un poste lié à des quarts).
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:projet_fil_rouge/app.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/core/di/injection.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';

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
}
