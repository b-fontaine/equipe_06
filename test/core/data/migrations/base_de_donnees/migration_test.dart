// dart format width=80
// ignore_for_file: unused_local_variable, unused_import
import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';

import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  group('simple database migrations', () {
    // These simple tests verify all possible schema updates with a simple (no
    // data) migration. This is a quick way to ensure that written database
    // migrations properly alter the schema.
    const versions = GeneratedHelper.versions;
    for (final (i, fromVersion) in versions.indexed) {
      group('from $fromVersion', () {
        for (final toVersion in versions.skip(i + 1)) {
          test('to $toVersion', () async {
            final schema = await verifier.schemaAt(fromVersion);
            final db = BaseDeDonnees(schema.newConnection());
            await verifier.migrateAndValidate(db, toVersion);
            await db.close();
          });
        }
      });
    }
  });

  // Les jets enregistrés en version 1 doivent survivre au passage en version 2.
  test('migration from v1 to v2 does not corrupt data', () async {
    final oldJetsData = <v1.JetsData>[
      const v1.JetsData(
        id: 1,
        valeur: 12,
        dd: 10,
        reussi: 1,
        lanceLe: 1764633600,
      ),
    ];
    final expectedNewJetsData = <v2.JetsData>[
      const v2.JetsData(
        id: 1,
        valeur: 12,
        dd: 10,
        reussi: 1,
        lanceLe: 1764633600,
      ),
    ];

    await verifier.testWithDataIntegrity(
      oldVersion: 1,
      newVersion: 2,
      createOld: v1.DatabaseAtV1.new,
      createNew: v2.DatabaseAtV2.new,
      openTestedDatabase: BaseDeDonnees.new,
      createItems: (batch, oldDb) {
        batch.insertAll(oldDb.jets, oldJetsData);
      },
      validateItems: (newDb) async {
        expect(expectedNewJetsData, await newDb.select(newDb.jets).get());
      },
    );
  });
}
