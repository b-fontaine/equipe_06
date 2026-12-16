// Cas d'usage : exporter les TRS de la campagne en CSV, une ligne par quart.
// Séparateur « ; », virgule décimale (Excel en français). « n.c. » : non calculable.
import '../../../../core/domain/roles/utilisateur_courant.dart';
import '../entities/campagne.dart';
import '../regles/trs_du_quart.dart';
import '../roles/garde_trs.dart';

class ExporterTrs {
  ExporterTrs({UtilisateurCourant? utilisateur})
    : _utilisateur = utilisateur ?? utilisateurParDefaut();

  final UtilisateurCourant _utilisateur;

  /// Réservé au responsable ; lève AccesRefuse sinon.
  String call(Campagne campagne) {
    gardeResponsable.verifier(_utilisateur);
    final codes = {for (final p in campagne.postes) p.id: p.code};
    return [
      'poste;quart_debut_utc;requis_min;marche_min;disponibilite;performance;qualite;trs',
      for (final f in campagne.fiches) _ligne(codes[f.posteId]!, f),
    ].map((l) => '$l\n').join();
  }

  static String _ligne(String poste, FicheQuart f) {
    final t = calculerTrsDuQuart(f.quart, f.declarations, f.arrets);
    final debut = f.quart.debutUtc.toIso8601String().split('.').first;
    return [
      _texte(poste),
      '${debut}Z',
      t.requis.inMinutes,
      t.marche.inMinutes,
      _pourcent(t.disponibilite),
      _pourcent(t.performance),
      _pourcent(t.qualite),
      _pourcent(t.trs),
    ].join(';');
  }

  /// Un texte saisi librement : jamais lu comme une formule par un tableur (apostrophe devant
  /// `=`, `+`, `-`, `@`), jamais réparti sur deux cellules (guillemets).
  static String _texte(String valeur) {
    final sur = RegExp(r'^\s*[=+\-@]').hasMatch(valeur) ? "'$valeur" : valeur;
    return sur.contains(RegExp(r'[;"\r\n]'))
        ? '"${sur.replaceAll('"', '""')}"'
        : sur;
  }

  /// Des dixièmes de point, écrits « 86,7 ».
  static String _pourcent(int? dixiemes) =>
      dixiemes == null ? 'n.c.' : '${dixiemes ~/ 10},${dixiemes % 10}';
}
