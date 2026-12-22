// L'atelier d'essai (test/donnees/atelier/) rejoué dans une vraie base SQLite, sur disque,
// par les cas d'usage de l'application, puis comparé aux résultats calculés à part.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/features/trs/data/campagne_repository_drift.dart';
import 'package:projet_fil_rouge/features/trs/data/lecteur_csv_texte.dart';
import 'package:projet_fil_rouge/features/trs/data/table_arrets.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/arret.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/quart.dart';
import 'package:projet_fil_rouge/features/trs/domain/regles/plages.dart';
import 'package:projet_fil_rouge/features/trs/domain/usecases/creer_ordre.dart';
import 'package:projet_fil_rouge/features/trs/domain/usecases/creer_quart.dart';
import 'package:projet_fil_rouge/features/trs/domain/usecases/enregistrer_arret.dart';
import 'package:projet_fil_rouge/features/trs/domain/usecases/exporter_trs.dart';
import 'package:projet_fil_rouge/features/trs/domain/usecases/importer_declarations.dart';

String _fichier(String nom) =>
    File('test/donnees/atelier/$nom').readAsStringSync();

Future<RapportImport> _remplir(CampagneRepositoryDrift repository) async {
  const postes = [
    'Approvisionnement',
    'Brasage',
    'Contrôle visuel',
    'Vissage',
    'Étalonnage et test',
    'Conditionnement',
  ];
  final idPostes = <String, int>{
    for (final (i, nom) in postes.indexed)
      'P${i + 1}': await repository.creerPoste(
        code: 'P${i + 1}',
        nom: nom,
        machine: 'Machine ${i + 1}',
      ),
  };
  const ordres = [
    ('OF-2611-01', 'Capteur CT-12', 25),
    ('OF-2611-02', 'Capteur CT-15', 32),
    ('OF-2611-03', 'Capteur CT-20', 40),
  ];
  for (final (numero, produit, cycleS) in ordres) {
    await CreerOrdre(repository)(
      await repository.lire(),
      numero: numero,
      produit: produit,
      quantiteLancee: 3000,
      tempsCycleIdealS: cycleS,
    );
  }
  final premierQuart = DateTime.utc(2026, 11, 17, 5);
  for (var i = 0; i < 6; i++) {
    final debut = premierQuart.add(Duration(hours: 8 * i));
    for (final id in idPostes.values) {
      await CreerQuart(repository)(
        await repository.lire(),
        id,
        Quart(debutUtc: debut, finUtc: debut.add(const Duration(hours: 8))),
      );
    }
  }
  for (final (numero: _, :valeurs)
      in LecteurCsvTexte().lire(_fichier('arrets.csv')).lignes) {
    final debutQuart = DateTime.parse(valeurs['quart_debut_utc']!);
    final campagne = await repository.lire();
    await EnregistrerArret(repository)(
      campagne.fiches.singleWhere(
        (f) =>
            f.posteId == idPostes[valeurs['poste']] &&
            f.quart.debutUtc == debutQuart,
      ),
      Arret(
        categorie: CategorieArret
            .values[categoriesArret.indexOf(valeurs['categorie']!)],
        debutUtc: DateTime.parse(valeurs['debut_utc']!),
        finUtc: DateTime.parse(valeurs['fin_utc']!),
        commentaire: valeurs['commentaire']!,
        ticketGmao: valeurs['ticket_gmao']!.isEmpty
            ? null
            : valeurs['ticket_gmao'],
      ),
    );
  }
  return ImporterDeclarations(repository, LecteurCsvTexte())(
    _fichier('declarations.csv'),
  );
}

void main() {
  late Directory dossier;
  late BaseDeDonnees base;
  late RapportImport rapport;

  setUpAll(() async {
    dossier = Directory.systemTemp.createTempSync('atelier_trs');
    final fichier = File('${dossier.path}/atelier.sqlite');
    final saisie = BaseDeDonnees(NativeDatabase(fichier));
    rapport = await _remplir(CampagneRepositoryDrift(saisie));
    // Fermée puis rouverte : on relit ce qui est vraiment écrit sur le disque.
    await saisie.close();
    base = BaseDeDonnees(NativeDatabase(fichier));
  });
  tearDownAll(() async {
    await base.close();
    dossier.deleteSync(recursive: true);
  });

  test('les 44 déclarations sont importées, sans rejet', () {
    expect(rapport.importees, 44);
    expect(rapport.rejets, isEmpty);
  });

  test('la base rouverte est complète et intègre', () async {
    final campagne = await CampagneRepositoryDrift(base).lire();
    expect(campagne.postes, hasLength(6));
    expect(campagne.fiches, hasLength(36));
    expect(campagne.fiches.expand((f) => f.arrets), hasLength(105));
    expect(campagne.fiches.expand((f) => f.declarations), hasLength(44));
    expect(await base.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    final integrite = await base
        .customSelect('PRAGMA integrity_check')
        .getSingle();
    expect(integrite.data.values.single, 'ok');
  });

  test('D, P, Q et TRS des 36 quarts sont ceux calculés à part', () async {
    final campagne = await CampagneRepositoryDrift(base).lire();
    final obtenu = ExporterTrs()(campagne).trim().split('\n');
    final attendu = _fichier('trs_attendus.csv').trim().split(RegExp(r'\r?\n'));
    expect(obtenu, attendu);
  });

  test('Pareto de l’atelier : la panne d’abord, à la minute près', () async {
    final campagne = await CampagneRepositoryDrift(base).lire();
    expect(
      [
        for (final p in pertesParCategorie(campagne.fiches))
          (p.categorie, p.duree.inMinutes),
      ],
      [
        (CategorieArret.panne, 921),
        (CategorieArret.microArret, 216),
        (CategorieArret.changementSerie, 69),
        (CategorieArret.attenteMatiere, 36),
      ],
    );
  });
}
