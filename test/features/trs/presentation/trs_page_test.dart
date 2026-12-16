// Lisibilité du tableau de bord : aucun mot coupé en deux ni texte tronqué dans les cartes.
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:projet_fil_rouge/core/presentation/theme_app.dart';
import 'package:projet_fil_rouge/features/trs/presentation/donnees_demo.dart';
import 'package:projet_fil_rouge/features/trs/presentation/trs_page.dart';
import 'package:projet_fil_rouge/features/trs/presentation/widgets_immersion.dart';

/// Mots de l'écran répartis sur deux lignes (« calculabl / e »).
List<String> motsCoupes(WidgetTester tester) => [
  for (final p in tester.renderObjectList<RenderParagraph>(
    find.byType(RichText),
  ))
    for (final mot in RegExp(
      r'[\p{L}\d,]+',
      unicode: true,
    ).allMatches(p.text.toPlainText()))
      if (p
              .getBoxesForSelection(
                TextSelection(baseOffset: mot.start, extentOffset: mot.end),
              )
              .map((b) => b.top.round())
              .toSet()
              .length >
          1)
        mot[0]!,
];

Future<void> ouvrirTrs(WidgetTester tester, double largeur) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(largeur, 3000);
  addTearDown(tester.view.reset);
  // Le convoyeur tourne en boucle : sans animation, pumpAndSettle se termine.
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  await tester.pumpWidget(
    MaterialApp(theme: themeClair(), home: const TrsPage()),
  );
  await tester.pumpAndSettle();
}

void main() {
  // La vraie police : celle des tests a des lettres bien plus larges.
  setUpAll(() async {
    final inter = FontLoader('Inter');
    for (final graisse in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      final octets = File('assets/fonts/Inter-$graisse.ttf').readAsBytesSync();
      inter.addFont(Future.value(ByteData.sublistView(octets)));
    }
    await inter.load();
  });

  testWidgets('l’exemple des jets n’est pas proposé sur le tableau de bord', (
    tester,
  ) async {
    await ouvrirTrs(tester, 1366);
    expect(find.text('TRS de la ligne 4'), findsOneWidget);
    expect(find.text('Jets de dé'), findsNothing);
  });

  testWidgets('animations actives : les cartes s’affichent et s’inclinent', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1366, 3000);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(theme: themeClair(), home: const TrsPage()),
    );
    // Pas de pumpAndSettle : le convoyeur tourne en boucle.
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);

    final carte = find.byType(Carte3D).first;
    Matrix4 inclinaison() => tester
        .widget<Transform>(
          find.descendant(of: carte, matching: find.byType(Transform)).first,
        )
        .transform;
    final aPlat = inclinaison();

    final souris = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await souris.addPointer(location: Offset.zero);
    addTearDown(souris.removePointer);
    // Coin bas droit de la carte : inclinaison maximale, soit 0,07 radian.
    await souris.moveTo(tester.getBottomRight(carte) - const Offset(1, 1));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    expect(inclinaison(), isNot(aPlat));
    expect(inclinaison().entry(2, 1), closeTo(-0.07, 0.002));

    await souris.moveTo(Offset.zero);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(inclinaison(), aPlat);
  });

  for (final largeur in [800.0, 1024.0, 1366.0]) {
    testWidgets('aucun mot coupé, largeur ${largeur.round()}', (tester) async {
      await ouvrirTrs(tester, largeur);
      for (final quart in quartsDemo) {
        await tester.tap(find.widgetWithText(ChoiceChip, quart.titre));
        await tester.pumpAndSettle();
        expect(motsCoupes(tester), isEmpty, reason: quart.titre);
      }
    });

    testWidgets(
      '« Plafonnée à 100 % » est entier, largeur ${largeur.round()}',
      (tester) async {
        await ouvrirTrs(tester, largeur);
        await tester.tap(find.widgetWithText(ChoiceChip, 'Mardi 6 octobre'));
        await tester.pumpAndSettle();
        final texte = tester.renderObject<RenderParagraph>(
          find.text('Plafonnée à 100 %'),
        );
        expect(
          texte.size.width,
          greaterThanOrEqualTo(
            texte.getMaxIntrinsicWidth(double.infinity).floor(),
          ),
        );
      },
    );
  }
}
