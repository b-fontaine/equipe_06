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
    this.id,
    this.commentaire = '',
    this.ticketGmao,
  });

  final CategorieArret categorie;
  final DateTime debutUtc;
  final DateTime finUtc;

  /// Nul tant que l'arrêt n'est pas enregistré.
  final int? id;

  /// Texte libre ; jamais de nom de personne.
  final String commentaire;
  final String? ticketGmao;

  @override
  List<Object?> get props => [
    categorie,
    debutUtc,
    finUtc,
    id,
    commentaire,
    ticketGmao,
  ];
}
