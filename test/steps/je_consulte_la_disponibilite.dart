// @dart=3.6
import 'package:flutter_test/flutter_test.dart';

import '../helpers/ouvrir_application.dart';
import '../helpers/quart_de_scenario.dart';

/// Usage: je consulte la disponibilité
Future<void> jeConsulteLaDisponibilite(WidgetTester tester) async {
  await ouvrirApplication(tester, quarts: quartDeScenario);
  await tester.tap(find.byTooltip('Disponibilité du quart'));
  await tester.pumpAndSettle();
}
