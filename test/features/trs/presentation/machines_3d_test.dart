// Les 6 machines de la ligne 4 : leurs modèles viennent du catalogue 3D, qui n'est pas publié.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/features/trs/presentation/donnees_demo.dart';
import 'package:projet_fil_rouge/features/trs/presentation/machines_3d.dart';

const _dossier = 'catalogue-machines-3d';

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

  test('le site publie les 6 machines de la ligne, et elles seules', () {
    final noms = [
      for (final f in Directory('web').listSync(recursive: true))
        f.path.replaceAll(r'\', '/').split('/').last,
    ];
    final publiees = {
      for (final n in noms) ?RegExp(r'^M-\d\d').firstMatch(n)?.group(0),
    };
    expect(publiees, {for (final f in fichesLigne4.values) f.id});
    expect(noms.where((n) => n.contains('.step')), isEmpty);

    // Copies du catalogue : à recopier dans web/ligne4-3d/ si l'original change.
    for (final chemin in [
      'machines.js',
      for (final id in publiees) ...[
        'models/$id.gltf.json',
        for (final t in ['couleur', 'orm', 'relief']) 'textures/${id}_$t.webp',
      ],
    ]) {
      expect(
        File('web/ligne4-3d/$chemin').readAsBytesSync(),
        File('$_dossier/$chemin').readAsBytesSync(),
        reason: chemin,
      );
    }
  });
}
