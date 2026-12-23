// États de l'écran de la campagne.
import 'package:equatable/equatable.dart';

import '../domain/entities/campagne.dart';

sealed class CampagneState extends Equatable {
  const CampagneState();

  @override
  List<Object?> get props => [];
}

final class CampagneChargement extends CampagneState {
  const CampagneChargement();
}

final class CampagneErreur extends CampagneState {
  const CampagneErreur(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class CampagnePret extends CampagneState {
  const CampagnePret({
    required this.campagne,
    required this.jour,
    required this.posteId,
    this.debutUtc,
    this.posteOperateur,
  });

  final Campagne campagne;

  /// Jour affiché, en heure de Paris, à minuit.
  final DateTime jour;
  final int posteId;

  /// Début du quart choisi ; nul = le premier du jour.
  final DateTime? debutUtc;

  /// Poste que l'opérateur vient de choisir : sans lui, choisir le poste déjà affiché
  /// donnerait un état égal au précédent, et l'écran ne se redessinerait pas.
  final int? posteOperateur;

  @override
  List<Object?> get props => [
    campagne,
    jour,
    posteId,
    debutUtc,
    posteOperateur,
  ];
}
