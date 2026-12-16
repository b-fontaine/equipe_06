// Valeurs FICTIVES figées, pour essayer les widgets du tableau de bord sans base de données
// (voir TrsPage et son test). L'application, elle, affiche la campagne calculée (CampagnePage).
import 'package:material_ui/material_ui.dart';

import 'modeles_vue.dart';

const quartsDemo = [
  QuartVue(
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
  QuartVue(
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
  QuartVue(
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
  QuartVue(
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
  QuartVue(
    titre: 'Quart sans production',
    detail: '480 min · poste fermé, temps requis : 0 min',
    dureeMin: 480,
    requisMin: 0,
    margeMin: 0,
    note: 'Aucun temps requis : le TRS ne peut pas être calculé.',
    plages: [PlageDuQuart(EtatPlage.pause, 480)],
  ),
];

// Une cause = une couleur constante (fiche des vues, section 4), distincte de D, P et Q. Triées par minutes perdues.
const causesDemo = [
  CauseArret('Panne mécanique', 142, Color(0xFFFF375F)),
  CauseArret('Changement de série', 96, Color(0xFF8B5CF6)),
  CauseArret('Attente matière', 71, Color(0xFFB7791F)),
  CauseArret('Réglage', 48, Color(0xFFE05CA8)),
  CauseArret('Défaut qualité', 33, Color(0xFF64748B)),
  CauseArret('Micro-arrêts', 21, Color(0xFF98989D)),
];

const ofsDemo = [
  OfVue('OF-0412', 'Carte de commande A', 1840, 2400),
  OfVue('OF-0413', 'Module capteur B', 960, 1200),
  OfVue('OF-0414', 'Carte de commande C', 310, 1500),
  OfVue('OF-0415', 'Alimentation D', 2000, 2000),
];

const pannesSansTicketDemo = [
  PanneSansTicket('Poste 2', '24 oct. · 23:10', 60, 'Panne mécanique'),
  PanneSansTicket('Poste 4', '6 oct. · 13:30', 30, 'Panne mécanique'),
  PanneSansTicket('Poste 5', '2 oct. · 09:45', 25, 'Défaut capteur'),
];

/// Carte de chaleur : TRS (dixièmes de point) par poste (lignes) et par quart (colonnes, dans
/// l'ordre de [quartsDemo]). Données fictives ; `null` = non calculable. Le poste 1 reprend
/// les valeurs de [quartsDemo].
const machinesLigne4 = [
  MachineVue(1, 'Approvisionnement', 'Magasin robotisé de composants'),
  MachineVue(2, 'Brasage', 'Îlot de brasage sélectif'),
  MachineVue(3, 'Contrôle visuel', 'Station de vision'),
  MachineVue(4, 'Vissage', 'Cobot de vissage'),
  MachineVue(5, 'Étalonnage', 'Banc d’étalonnage automatique'),
  MachineVue(6, 'Conditionnement', 'Étiqueteuse et conditionneuse automatique'),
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

const donneesDemo = DonneesTableau(
  quarts: quartsDemo,
  machines: machinesLigne4,
  chaleur: chaleurDemo,
  causes: causesDemo,
  ofs: ofsDemo,
  pannes: pannesSansTicketDemo,
);
