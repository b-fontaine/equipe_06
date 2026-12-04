// @dart=3.6
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/arret.dart';

import '../helpers/quart_de_scenario.dart';

const _categories = {
  'pause': CategorieArret.pause,
  'panne': CategorieArret.panne,
  'changement_serie': CategorieArret.changementSerie,
};

/// Usage: un arrêt {'panne'} du {'2026-10-06T07:00Z'} au {'2026-10-06T07:45Z'}
Future<void> unArretDuAu(
    WidgetTester tester, String categorie, String debut, String fin) async {
  quartDeScenario.arrets.add(Arret(
    categorie: _categories[categorie]!,
    debutUtc: DateTime.parse(debut),
    finUtc: DateTime.parse(fin),
  ));
}
