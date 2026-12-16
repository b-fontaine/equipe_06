// Ce que les widgets du tableau de bord affichent : des valeurs prêtes, sans règle métier.
import 'package:material_ui/material_ui.dart';

/// État d'une plage de temps d'un quart (affiché dans la frise).
enum EtatPlage {
  marche,
  pause,
  panne,
  changementDeSerie,
  maintenance,
  etalonnage,
  attenteMatiere,
  microArret,
}

class PlageDuQuart {
  const PlageDuQuart(this.etat, this.minutes);
  final EtatPlage etat;
  final int minutes;
}

class QuartVue {
  const QuartVue({
    required this.titre,
    required this.detail,
    required this.dureeMin,
    required this.requisMin,
    required this.margeMin,
    required this.plages,
    this.disponibilite,
    this.performance,
    this.qualite,
    this.trs,
    this.performancePlafonnee = false,
    this.note,
    this.detailPerformance = 'cadence mesurée / cadence idéale',
    this.detailQualite = 'pièces bonnes / pièces produites',
  });

  final String titre;
  final String detail;

  /// Durée réelle du quart, en minutes.
  final int dureeMin;
  final int requisMin;

  /// Temps de marche, en minutes.
  final int margeMin;
  final List<PlageDuQuart> plages;

  /// Pourcentages en dixièmes de point ; `null` = non calculable.
  final int? disponibilite;
  final int? performance;
  final int? qualite;
  final int? trs;
  final bool performancePlafonnee;
  final String? note;
  final String detailPerformance;
  final String detailQualite;
}

/// Cause d'arrêt et minutes perdues (campagne fictive).
class CauseArret {
  const CauseArret(this.libelle, this.minutes, this.couleur);
  final String libelle;
  final int minutes;
  final Color couleur;
}

class OfVue {
  const OfVue(this.numero, this.produit, this.bonnes, this.lancees);
  final String numero;
  final String produit;
  final int bonnes;
  final int lancees;
}

class PanneSansTicket {
  const PanneSansTicket(
    this.poste,
    this.quand,
    this.dureeMin,
    this.cause, [
    this.arretId,
  ]);
  final String poste;
  final String quand;
  final int dureeMin;
  final String cause;

  /// Arrêt enregistré à régulariser ; nul dans les valeurs figées.
  final int? arretId;
}

/// Une machine de la ligne 4 (source : docs/usine_fictive.md).
class MachineVue {
  const MachineVue(this.numero, this.nomCourt, this.machine);
  final int numero;
  final String nomCourt;
  final String machine;
}

/// Tout le contenu du tableau de bord pour un jour et un poste.
class DonneesTableau {
  const DonneesTableau({
    required this.quarts,
    required this.machines,
    required this.chaleur,
    required this.causes,
    required this.ofs,
    required this.pannes,
    this.causesCampagne,
  });

  final List<QuartVue> quarts;
  final List<MachineVue> machines;

  /// TRS en dixièmes de point, par machine (lignes) et par quart (colonnes).
  final List<List<int?>> chaleur;

  /// Pertes du quart choisi, et de toute la campagne si elles sont connues.
  final List<CauseArret> causes;
  final List<CauseArret>? causesCampagne;
  final List<OfVue> ofs;
  final List<PanneSansTicket> pannes;
}
