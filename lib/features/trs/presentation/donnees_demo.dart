// Données FICTIVES de démonstration pour les 4 vues TRS.
//
// Les pourcentages sont déjà calculés, en dixièmes de point (867 = 86,7 %) : cette couche
// n'applique aucune règle métier. Quand le `domain/` du TRS existera, ces valeurs viendront
// de ses cas d'usage et ce fichier pourra disparaître.
import 'package:material_ui/material_ui.dart';

/// État d'une plage de temps d'un quart (affiché dans la frise).
enum EtatPlage { marche, pause, panne, changementDeSerie }

class PlageDuQuart {
  const PlageDuQuart(this.etat, this.minutes);
  final EtatPlage etat;
  final int minutes;
}

class QuartDemo {
  const QuartDemo({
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
}

const quartsDemo = [
  QuartDemo(
    titre: 'Quart type',
    detail: '480 min · pause 30, panne 45, changement de série 15',
    dureeMin: 480,
    requisMin: 450,
    margeMin: 390,
    disponibilite: 867,
    performance: 920,
    qualite: 980,
    trs: 781,
    plages: [
      PlageDuQuart(EtatPlage.marche, 150),
      PlageDuQuart(EtatPlage.pause, 30),
      PlageDuQuart(EtatPlage.marche, 100),
      PlageDuQuart(EtatPlage.panne, 45),
      PlageDuQuart(EtatPlage.marche, 90),
      PlageDuQuart(EtatPlage.changementDeSerie, 15),
      PlageDuQuart(EtatPlage.marche, 50),
    ],
  ),
  QuartDemo(
    titre: 'Mardi 6 octobre',
    detail: '06:00 à 14:00 (Paris) · panne de 13:30 à 14:30',
    dureeMin: 480,
    requisMin: 480,
    margeMin: 450,
    disponibilite: 938,
    performance: 1000,
    qualite: 990,
    trs: 928,
    performancePlafonnee: true,
    note: 'Arrêt tronqué : la panne déclarée dure 60 min, 30 min seulement tombent dans le quart.',
    plages: [
      PlageDuQuart(EtatPlage.marche, 450),
      PlageDuQuart(EtatPlage.panne, 30),
    ],
  ),
  QuartDemo(
    titre: 'Nuit du 24 au 25 octobre',
    detail: 'Changement d’heure · 540 min',
    dureeMin: 540,
    requisMin: 510,
    margeMin: 450,
    disponibilite: 882,
    performance: 950,
    qualite: 970,
    trs: 813,
    plages: [
      PlageDuQuart(EtatPlage.marche, 200),
      PlageDuQuart(EtatPlage.pause, 30),
      PlageDuQuart(EtatPlage.marche, 150),
      PlageDuQuart(EtatPlage.panne, 60),
      PlageDuQuart(EtatPlage.marche, 100),
    ],
  ),
  QuartDemo(
    titre: 'Sans aucun arrêt',
    detail: '480 min · aucun arrêt déclaré',
    dureeMin: 480,
    requisMin: 480,
    margeMin: 480,
    disponibilite: 1000,
    performance: 970,
    qualite: 990,
    trs: 960,
    plages: [PlageDuQuart(EtatPlage.marche, 480)],
  ),
  QuartDemo(
    titre: 'Quart sans production',
    detail: '480 min · poste fermé, temps requis : 0 min',
    dureeMin: 480,
    requisMin: 0,
    margeMin: 0,
    note: 'Aucun temps requis : le TRS ne peut pas être calculé.',
    plages: [PlageDuQuart(EtatPlage.pause, 480)],
  ),
];

/// Cause d'arrêt et minutes perdues (campagne fictive).
class CauseArret {
  const CauseArret(this.libelle, this.minutes, this.couleur);
  final String libelle;
  final int minutes;
  final Color couleur;
}

// Une cause = une couleur constante (fiche des vues, section 4), distincte de D, P et Q. Triées par minutes perdues.
const causesDemo = [
  CauseArret('Panne mécanique', 142, Color(0xFFFF375F)),
  CauseArret('Changement de série', 96, Color(0xFF8B5CF6)),
  CauseArret('Attente matière', 71, Color(0xFFB7791F)),
  CauseArret('Réglage', 48, Color(0xFFE05CA8)),
  CauseArret('Défaut qualité', 33, Color(0xFF64748B)),
  CauseArret('Micro-arrêts', 21, Color(0xFF98989D)),
];

class OfDemo {
  const OfDemo(this.numero, this.produit, this.bonnes, this.lancees);
  final String numero;
  final String produit;
  final int bonnes;
  final int lancees;
}

const ofsDemo = [
  OfDemo('OF-0412', 'Carte de commande A', 1840, 2400),
  OfDemo('OF-0413', 'Module capteur B', 960, 1200),
  OfDemo('OF-0414', 'Carte de commande C', 310, 1500),
  OfDemo('OF-0415', 'Alimentation D', 2000, 2000),
];

class PanneSansTicket {
  const PanneSansTicket(this.poste, this.quand, this.dureeMin, this.cause);
  final String poste;
  final String quand;
  final int dureeMin;
  final String cause;
}

const pannesSansTicketDemo = [
  PanneSansTicket('Poste 2', '24 oct. · 23:10', 60, 'Panne mécanique'),
  PanneSansTicket('Poste 4', '6 oct. · 13:30', 30, 'Panne mécanique'),
  PanneSansTicket('Poste 5', '2 oct. · 09:45', 25, 'Défaut capteur'),
];

/// Carte de chaleur : TRS (dixièmes de point) par poste (lignes) et par quart (colonnes, dans
/// l'ordre de [quartsDemo]). Données fictives ; `null` = non calculable. Le poste 1 reprend
/// les valeurs de [quartsDemo].
/// Une machine de la ligne 4 (source : docs/usine_fictive.md). À remplacer quand l'équipe fournit les vraies données.
class MachineDemo {
  const MachineDemo(this.numero, this.nomCourt, this.machine);
  final int numero;
  final String nomCourt;
  final String machine;
}

const machinesLigne4 = [
  MachineDemo(1, 'Approvisionnement', 'Magasin robotisé de composants'),
  MachineDemo(2, 'Brasage', 'Îlot de brasage sélectif'),
  MachineDemo(3, 'Contrôle visuel', 'Station de vision'),
  MachineDemo(4, 'Vissage', 'Cobot de vissage'),
  MachineDemo(5, 'Étalonnage', 'Banc d’étalonnage automatique'),
  MachineDemo(
    6,
    'Conditionnement',
    'Étiqueteuse et conditionneuse automatique',
  ),
];

/// Un modèle de capteur fabriqué sur la ligne 4 (source : docs/usine_fictive.md, fictif).
class CapteurDemo {
  const CapteurDemo(this.modele, this.plage);
  final String modele;
  final String plage;
}

const gammeCapteursDemo = [
  CapteurDemo('CT-12', 'jusqu’à 120 °C'),
  CapteurDemo('CT-15', 'jusqu’à 150 °C'),
  CapteurDemo('CT-20', 'jusqu’à 200 °C'),
];

const chaleurDemo = <List<int?>>[
  [781, 928, 813, 960, null],
  [745, 861, 790, 912, null],
  [702, 884, 655, 938, null],
  [833, 797, 842, 951, null],
  [688, 905, 771, 922, null],
  [760, 842, 809, 975, null],
];
