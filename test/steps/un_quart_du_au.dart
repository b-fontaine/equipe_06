// @dart=3.6
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/features/trs/data/quarts_repository_memoire.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/quart.dart';

import '../helpers/quart_de_scenario.dart';

/// Usage: un quart du {'2026-10-06T04:00Z'} au {'2026-10-06T12:00Z'}
Future<void> unQuartDuAu(WidgetTester tester, String debut, String fin) async {
  quartDeScenario = QuartsRepositoryMemoire(
    quart: Quart(debutUtc: DateTime.parse(debut), finUtc: DateTime.parse(fin)),
    arrets: [],
  );
}
