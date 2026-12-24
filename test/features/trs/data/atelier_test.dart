// La mini base de l'atelier d'essai (test/donnees/) : saisie dans une vraie base SQLite, sur
// disque, par les cas d'usage de l'application, puis comparée aux résultats calculés à part.
// Le fichier reste dans build/atelier_essai.sqlite, pour l'ouvrir avec un outil SQLite.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/features/trs/data/campagne_repository_drift.dart';
import 'package:projet_fil_rouge/features/trs/data/lecteur_csv_texte.dart';
import 'package:projet_fil_rouge/features/trs/data/table_arrets.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/arret.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/campagne.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/quart.dart';
import 'package:projet_fil_rouge/features/trs/domain/regles/plages.dart';
import 'package:projet_fil_rouge/features/trs/domain/usecases/creer_ordre.dart';
import 'package:projet_fil_rouge/features/trs/domain/usecases/creer_quart.dart';
import 'package:projet_fil_rouge/features/trs/domain/usecases/enregistrer_arret.dart';
import 'package:projet_fil_rouge/features/trs/domain/usecases/exporter_trs.dart';
import 'package:projet_fil_rouge/features/trs/domain/usecases/importer_declarations.dart';

String _fichier(String nom) =>
    File('test/donnees/atelier/$nom').readAsStringSync();

List<Map<String, String>> _lignes(String nom) => [
  for (final l in LecteurCsvTexte().lire(_fichier(nom)).lignes) l.valeurs,
];

Future<RapportImport> _remplir(CampagneRepositoryDrift repository) async {
  final postes = <String, int>{
    for (final p in _lignes('postes.csv'))
      p['code']!: await repository.creerPoste(
        code: p['code']!,
        nom: p['nom']!,
        machine: p['machine']!,
      ),
  };
  for (final o in _lignes('ordres.csv')) {
    await CreerOrdre(repository)(
      await repository.lire(),
      numero: o['numero_of']!,
      produit: o['produit']!,
      quantiteLancee: int.parse(o['quantite_lancee']!),
      tempsCycleIdealS: int.parse(o['temps_cycle_ideal_s']!),
    );
  }
  for (final q in _lignes('quarts.csv')) {
    final campagne = await repository.lire();
    for (final poste in postes.values) {
      await CreerQuart(repository)(
        campagne,
        poste,
        Quart(
          debutUtc: DateTime.parse(q['debut_utc']!),
          finUtc: DateTime.parse(q['fin_utc']!),
        ),
      );
    }
  }
  // Un arrêt par quart à chaque tour : la campagne est relue entre deux tours, pour que le
  // contrôle des chevauchements voie les arrêts déjà saisis.
  final aSaisir = <(int, DateTime), List<Map<String, String>>>{};
  for (final a in _lignes('arrets.csv')) {
    (aSaisir[(postes[a['poste']]!, DateTime.parse(a['quart_debut_utc']!))] ??=
            [])
        .add(a);
  }
  for (var tour = 0; aSaisir.values.any((l) => l.length > tour); tour++) {
    for (final f in (await repository.lire()).fiches) {
      final arrets = aSaisir[(f.posteId, f.quart.debutUtc)] ?? const [];
      if (tour >= arrets.length) continue;
      final a = arrets[tour];
      final ticket = a['ticket_gmao']!;
      await EnregistrerArret(repository)(
        f,
        Arret(
          categorie:
              CategorieArret.values[categoriesArret.indexOf(a['categorie']!)],
          debutUtc: DateTime.parse(a['debut_utc']!),
          finUtc: DateTime.parse(a['fin_utc']!),
          commentaire: a['commentaire']!,
          ticketGmao: ticket.isEmpty ? null : ticket,
        ),
      );
    }
  }
  return ImporterDeclarations(repository, LecteurCsvTexte())(
    _fichier('declarations.csv'),
  );
}

void main() {
  late BaseDeDonnees base;
  late RapportImport rapport;
  late Campagne campagne;

  setUpAll(() async {
    final fichier = File('build/atelier_essai.sqlite');
    fichier.parent.createSync(recursive: true);
    if (fichier.existsSync()) fichier.deleteSync();
    final saisie = BaseDeDonnees(NativeDatabase(fichier));
    rapport = await saisie.transaction(
      () => _remplir(CampagneRepositoryDrift(saisie)),
    );
    // Fermée puis rouverte : on relit ce qui est vraiment écrit sur le disque.
    await saisie.close();
    base = BaseDeDonnees(NativeDatabase(fichier));
    campagne = await CampagneRepositoryDrift(base).lire();
  });
  tearDownAll(() => base.close());

  test('toutes les déclarations sont importées, sans rejet', () {
    expect(rapport.rejets, isEmpty);
    expect(rapport.importees, _lignes('declarations.csv').length);
  });

  test('la base rouverte est complète et intègre', () async {
    expect(campagne.postes, hasLength(6));
    expect(campagne.ordres, hasLength(_lignes('ordres.csv').length));
    expect(campagne.fiches, hasLength(6 * _lignes('quarts.csv').length));
    expect(
      campagne.fiches.expand((f) => f.arrets),
      hasLength(_lignes('arrets.csv').length),
    );
    expect(
      campagne.fiches.expand((f) => f.declarations),
      hasLength(rapport.importees),
    );
    expect(await base.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    final integrite = await base
        .customSelect('PRAGMA integrity_check')
        .getSingle();
    expect(integrite.data.values.single, 'ok');
  });

  test('D, P, Q et TRS de chaque quart sont ceux calculés à part', () {
    final obtenu = ExporterTrs()(campagne).trim().split('\n');
    final attendu = _fichier('trs_attendus.csv').trim().split(RegExp(r'\r?\n'));
    expect(attendu, hasLength(739));
    expect(obtenu, attendu);
  });

  test('Pareto : les minutes perdues par cause, dans le même ordre', () {
    expect(
      [
        for (final p in pertesParCategorie(campagne.fiches))
          (categoriesArret[p.categorie.index], '${p.duree.inMinutes}'),
      ],
      [
        for (final p in _lignes('pertes_attendues.csv'))
          (p['categorie'], p['minutes']),
      ],
    );
  });

  test('la nuit du passage à l’heure d’été dure 7 heures', () {
    final nuit = campagne.fiches.last.quart;
    expect(nuit.debutUtc, DateTime.utc(2026, 3, 28, 21));
    expect(nuit.finUtc.difference(nuit.debutUtc).inMinutes, 420);
  });
}
