// Liens entre les 6 machines de la ligne 4 et le catalogue 3D livré dans web/.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:projet_fil_rouge/features/trs/presentation/donnees_demo.dart';
import 'package:projet_fil_rouge/features/trs/presentation/liens_catalogue.dart';

const _dossier = 'web/catalogue-machines-3d';

void main() {
  final fiches = {
    for (final m
        in (jsonDecode(File('$_dossier/data.json').readAsStringSync())
                as Map<String, dynamic>)['machines']
            as List)
      (m as Map<String, dynamic>)['id'] as String: m['nom'] as String,
  };

  test('le catalogue livré est complet : 65 machines et leurs fichiers', () {
    expect(fiches, hasLength(65));
    for (final id in fiches.keys) {
      for (final chemin in [
        'models/$id.gltf.json',
        'textures/${id}_couleur.webp',
        'textures/${id}_orm.webp',
        'textures/${id}_relief.webp',
        'thumbs/$id.jpg',
        'step/$id.step.txt',
      ]) {
        expect(File('$_dossier/$chemin').existsSync(), isTrue, reason: chemin);
      }
    }
  });

  test('chaque poste de la ligne 4 a une fiche du catalogue, au bon nom', () {
    expect(fichesLigne4.keys, machinesLigne4.map((m) => m.numero));
    for (final fiche in fichesLigne4.values) {
      expect(fiches[fiche.id], fiche.nom);
    }
  });

  testWidgets('les boutons ouvrent la bonne fiche et le catalogue entier', (
    tester,
  ) async {
    final ouverts = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LiensCatalogue(machines: machinesLigne4, ouvrir: ouverts.add),
        ),
      ),
    );
    await tester.tap(find.textContaining('M-64'));
    await tester.tap(find.text('Voir les 65 machines'));
    expect(ouverts, [
      'catalogue-machines-3d/index.html#M-64',
      'catalogue-machines-3d/index.html',
    ]);
  });
}
