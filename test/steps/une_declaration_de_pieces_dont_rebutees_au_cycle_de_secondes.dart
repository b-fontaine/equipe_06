// @dart=3.6
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/declaration.dart';

import '../helpers/quart_de_scenario.dart';

/// Usage: une déclaration de {2000} pièces dont {0} rebutées au cycle de {25} secondes
Future<void> uneDeclarationDePiecesDontRebuteesAuCycleDeSecondes(
    WidgetTester tester, num produites, num rebutees, num cycleS) async {
  quartDeScenario.declarations.add(Declaration(
    piecesProduites: produites.toInt(),
    piecesRebutees: rebutees.toInt(),
    tempsCycleIdealS: cycleS.toInt(),
  ));
}
