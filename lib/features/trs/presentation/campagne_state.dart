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
  });

  final Campagne campagne;

  /// Jour affiché, en heure de Paris, à minuit.
  final DateTime jour;
  final int posteId;

  /// Début du quart choisi ; nul = le premier du jour.
  final DateTime? debutUtc;

  @override
  List<Object?> get props => [campagne, jour, posteId, debutUtc];
}
