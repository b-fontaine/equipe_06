// Traduit la campagne calculée en valeurs à afficher. Les calculs viennent de `domain/`.
import 'package:material_ui/material_ui.dart';

import '../../../core/heure_de_paris.dart';
import '../domain/entities/arret.dart';
import '../domain/entities/campagne.dart';
import '../domain/entities/quart.dart';
import '../domain/regles/plages.dart';
import '../domain/regles/trs_du_quart.dart';
import 'campagne_state.dart';
import 'modeles_vue.dart';

String libelleCategorie(CategorieArret c) => switch (c) {
  CategorieArret.pause => 'Pause',
  CategorieArret.maintenancePreventive => 'Maintenance préventive',
  CategorieArret.etalonnage => 'Étalonnage',
  CategorieArret.panne => 'Panne',
  CategorieArret.changementSerie => 'Changement de série',
  CategorieArret.attenteMatiere => 'Attente matière',
  CategorieArret.microArret => 'Micro-arrêt',
};

EtatPlage _etat(CategorieArret? c) => switch (c) {
  null => EtatPlage.marche,
  CategorieArret.pause => EtatPlage.pause,
  CategorieArret.maintenancePreventive => EtatPlage.maintenance,
  CategorieArret.etalonnage => EtatPlage.etalonnage,
  CategorieArret.panne => EtatPlage.panne,
  CategorieArret.changementSerie => EtatPlage.changementDeSerie,
  CategorieArret.attenteMatiere => EtatPlage.attenteMatiere,
  CategorieArret.microArret => EtatPlage.microArret,
};

/// Une cause = une couleur constante ; seules les catégories non planifiées sont au Pareto.
Color _couleurCause(CategorieArret c) => switch (c) {
  CategorieArret.panne => const Color(0xFFFF375F),
  CategorieArret.changementSerie => const Color(0xFFFF9F0A),
  CategorieArret.attenteMatiere => const Color(0xFFB7791F),
  _ => const Color(0xFF8B5CF6),
};

/// `06:00` : heure de Paris d'un instant UTC.
String heureDeParis(DateTime utc) {
  final t = versParis(utc);
  return '${'${t.hour}'.padLeft(2, '0')}:${'${t.minute}'.padLeft(2, '0')}';
}

const _mois = [
  'janv.',
  'févr.',
  'mars',
  'avr.',
  'mai',
  'juin',
  'juil.',
  'août',
  'sept.',
  'oct.',
  'nov.',
  'déc.',
];

String _jourCourt(DateTime utc) {
  final t = versParis(utc);
  return '${t.day} ${_mois[t.month - 1]}';
}

/// Quarts qui commencent le jour [jour] à Paris, tous postes confondus, sans doublon.
List<Quart> quartsDuJour(Campagne campagne, DateTime jour) => {
  for (final f in campagne.fiches)
    if (DateUtils.isSameDay(versParis(f.quart.debutUtc), jour)) f.quart,
}.toList();

FicheQuart? _fiche(Campagne campagne, int posteId, Quart quart) {
  for (final f in campagne.fiches) {
    if (f.posteId == posteId && f.quart == quart) return f;
  }
  return null;
}

/// Rang du quart choisi dans [quarts], le premier à défaut.
int rangDuQuart(CampagnePret etat, List<Quart> quarts) {
  final rang = quarts.indexWhere((q) => q.debutUtc == etat.debutUtc);
  return rang < 0 ? 0 : rang;
}

/// Fiche du poste et du quart choisis ; nulle si ce poste n'a pas ce quart.
FicheQuart? ficheChoisie(CampagnePret etat) {
  final quarts = quartsDuJour(etat.campagne, etat.jour);
  if (quarts.isEmpty) return null;
  return _fiche(etat.campagne, etat.posteId, quarts[rangDuQuart(etat, quarts)]);
}

List<MachineVue> machinesDe(List<Poste> postes) => [
  for (final p in postes) MachineVue(p.id, p.nom, p.machine),
];

/// [ligne] : pour un opérateur, la campagne entière. Il ne voit que son poste, mais
/// l'avancement des OF se compte au dernier poste de la ligne.
DonneesTableau donneesDuTableau(CampagnePret etat, {Campagne? ligne}) {
  final CampagnePret(:campagne, :posteId) = etat;
  final postes = [
    for (final p in campagne.postes)
      if (ligne == null || p.id == posteId) p,
  ];
  final quarts = quartsDuJour(campagne, etat.jour);
  final choisie = ficheChoisie(etat);
  return DonneesTableau(
    quarts: [for (final q in quarts) _quart(q, _fiche(campagne, posteId, q))],
    machines: machinesDe(postes),
    chaleur: [
      for (final p in postes)
        [for (final q in quarts) _calculer(_fiche(campagne, p.id, q))?.trs],
    ],
    causes: _causes([?choisie]),
    causesCampagne: _causes(campagne.fiches),
    ofs: [for (final o in campagne.ordres) _ordre(ligne ?? campagne, o)],
    pannes: [
      for (final f in campagne.fiches)
        for (final a in f.arrets)
          if (a.categorie == CategorieArret.panne && a.ticketGmao == null)
            PanneSansTicket(
              'Poste ${f.posteId}',
              '${_jourCourt(a.debutUtc)} · ${heureDeParis(a.debutUtc)}',
              a.finUtc.difference(a.debutUtc).inMinutes,
              a.commentaire.isEmpty ? 'Panne' : a.commentaire,
              a.id,
            ),
    ],
  );
}

TrsDuQuart? _calculer(FicheQuart? f) =>
    f == null ? null : calculerTrsDuQuart(f.quart, f.declarations, f.arrets);

QuartVue _quart(Quart quart, FicheQuart? fiche) {
  final horaire =
      '${heureDeParis(quart.debutUtc)}–${heureDeParis(quart.finUtc)}';
  final titre = switch (horaire) {
    '06:00–14:00' => 'Matin',
    '14:00–22:00' => 'Après-midi',
    '22:00–06:00' => 'Nuit',
    _ => horaire,
  };
  final ouvertureMin = quart.finUtc.difference(quart.debutUtc).inMinutes;
  final detail = '$horaire à Paris · $ouvertureMin min';
  final calcul = _calculer(fiche);
  if (fiche == null || calcul == null) {
    return QuartVue(
      titre: titre,
      detail: detail,
      dureeMin: ouvertureMin,
      requisMin: 0,
      margeMin: 0,
      plages: const [],
      note: 'Ce poste n’a pas de quart sur cet horaire.',
    );
  }

  final produites = fiche.declarations.fold(0, (s, d) => s + d.piecesProduites);
  final rebutees = fiche.declarations.fold(0, (s, d) => s + d.piecesRebutees);
  final cycles = {for (final d in fiche.declarations) d.tempsCycleIdealS};
  return QuartVue(
    titre: titre,
    detail: detail,
    dureeMin: ouvertureMin,
    requisMin: calcul.requis.inMinutes,
    margeMin: calcul.marche.inMinutes,
    disponibilite: calcul.disponibilite,
    performance: calcul.performance,
    performancePlafonnee: calcul.performancePlafonnee,
    qualite: calcul.qualite,
    trs: calcul.trs,
    detailPerformance:
        '$produites pièces · cycle idéal ${cycles.isEmpty ? '?' : cycles.join(' et ')}\u00A0s',
    detailQualite: '${produites - rebutees} bonnes sur $produites produites',
    note: _note(fiche, calcul),
    plages: [
      for (final p in plagesDuQuart(quart, fiche.arrets))
        PlageDuQuart(_etat(p.categorie), p.duree.inMinutes),
    ],
  );
}

/// Ce qui surprendrait dans le résultat, expliqué ; nul s'il n'y a rien à dire.
String? _note(FicheQuart fiche, TrsDuQuart calcul) {
  final Quart(:debutUtc, :finUtc) = fiche.quart;
  final notes = [
    if (decalageDeParis(debutUtc) != decalageDeParis(finUtc))
      'Changement d’heure : ce quart dure ${calcul.ouverture.inMinutes} min.',
    if (calcul.trs == null)
      'Aucun temps requis : le TRS ne peut pas être calculé.'
    else if (fiche.declarations.isEmpty)
      'Aucune pièce déclarée : performance et qualité valent 0.',
    for (final a in fiche.arrets)
      if (a.debutUtc.isBefore(debutUtc) || a.finUtc.isAfter(finUtc))
        'Arrêt tronqué : ${libelleCategorie(a.categorie).toLowerCase()} de '
            '${a.finUtc.difference(a.debutUtc).inMinutes} min, dont une partie hors du quart.',
  ];
  return notes.isEmpty ? null : notes.join(' ');
}

List<CauseArret> _causes(Iterable<FicheQuart> fiches) => [
  for (final (:categorie, :duree) in pertesParCategorie(fiches))
    CauseArret(
      libelleCategorie(categorie),
      duree.inMinutes,
      _couleurCause(categorie),
    ),
];

/// Les pièces passent par les 6 postes : seules celles du dernier sont comptées, une fois.
OfVue _ordre(Campagne campagne, OrdreFabrication ordre) {
  var bonnes = 0;
  for (final f in campagne.fiches) {
    if (f.posteId != campagne.postes.last.id) continue;
    for (final d in f.declarations) {
      if (d.ordreId == ordre.id) bonnes += d.piecesProduites - d.piecesRebutees;
    }
  }
  return OfVue(ordre.numero, ordre.produit, bonnes, ordre.quantiteLancee);
}
