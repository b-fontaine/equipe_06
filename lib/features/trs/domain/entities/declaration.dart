// Entité métier : les pièces d'un quart pour un ordre de fabrication.
import 'package:equatable/equatable.dart';

class Declaration extends Equatable {
  const Declaration({
    required this.piecesProduites,
    required this.piecesRebutees,
    required this.tempsCycleIdealS,
    this.ordreId,
  });

  final int piecesProduites;
  final int piecesRebutees;

  /// Temps de cycle idéal de l'ordre de fabrication, en secondes.
  final int tempsCycleIdealS;

  /// Ordre de fabrication déclaré ; nul pour un calcul isolé.
  final int? ordreId;

  @override
  List<Object?> get props => [
    piecesProduites,
    piecesRebutees,
    tempsCycleIdealS,
    ordreId,
  ];
}
