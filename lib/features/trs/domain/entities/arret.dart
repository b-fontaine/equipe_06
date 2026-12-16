// Entité métier : un arrêt, avec sa catégorie et ses instants UTC.
import 'package:equatable/equatable.dart';

/// Un arrêt planifié réduit le temps requis ; les autres, le temps de marche.
enum CategorieArret {
  pause(planifie: true),
  maintenancePreventive(planifie: true),
  etalonnage(planifie: true),
  panne(planifie: false),
  changementSerie(planifie: false),
  attenteMatiere(planifie: false),
  microArret(planifie: false);

  const CategorieArret({required this.planifie});

  final bool planifie;
}

class Arret extends Equatable {
  const Arret({
    required this.categorie,
    required this.debutUtc,
    required this.finUtc,
  });

  final CategorieArret categorie;
  final DateTime debutUtc;
  final DateTime finUtc;

  @override
  List<Object?> get props => [categorie, debutUtc, finUtc];
}
