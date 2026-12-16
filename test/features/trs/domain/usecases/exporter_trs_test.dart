// Export CSV : un code de poste saisi librement ne devient ni formule ni colonne en plus.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/campagne.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/quart.dart';
import 'package:projet_fil_rouge/features/trs/domain/usecases/exporter_trs.dart';

/// La ligne exportée pour un quart du poste [code].
String _ligne(String code) {
  final csv =
      ExporterTrs(
        utilisateur: UtilisateurCourantSimule(role: Role.responsable),
      )(
        Campagne(
          postes: [Poste(id: 1, code: code, nom: 'Poste', machine: 'Machine')],
          ordres: const [],
          fiches: [
            FicheQuart(
              id: 1,
              posteId: 1,
              quart: Quart(
                debutUtc: DateTime.utc(2026, 10, 6, 4),
                finUtc: DateTime.utc(2026, 10, 6, 12),
              ),
              arrets: const [],
              declarations: const [],
            ),
          ],
        ),
      );
  return csv.substring(csv.indexOf('\n') + 1);
}

void main() {
  const suite = ';2026-10-06T04:00:00Z;480;480;';

  for (final code in ['=1+1', '+1', '-1', '@A1', ' =1+1', '\t=1+1']) {
    test('le code « $code » est neutralisé par une apostrophe', () {
      expect(_ligne(code), startsWith("'$code$suite"));
    });
  }

  test('un code ordinaire est exporté tel quel', () {
    expect(_ligne('L4-P1'), startsWith('L4-P1$suite'));
  });

  test('séparateur, guillemet et saut de ligne restent dans la cellule', () {
    expect(_ligne('a;b'), startsWith('"a;b"$suite'));
    expect(_ligne('a"b'), startsWith('"a""b"$suite'));
    expect(_ligne('a\nb'), startsWith('"a\nb"$suite'));
    expect(_ligne('a\rb'), startsWith('"a\rb"$suite'));
    expect(_ligne('=A1;B1'), startsWith('"\'=A1;B1"$suite'));
  });
}
