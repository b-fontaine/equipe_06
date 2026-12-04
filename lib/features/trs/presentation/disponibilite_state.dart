// États de l'écran de disponibilité.
import 'package:equatable/equatable.dart';

import '../domain/regles/trs.dart';

sealed class DisponibiliteState extends Equatable {
  const DisponibiliteState();

  @override
  List<Object?> get props => [];
}

/// Le quart est en cours de lecture.
final class DisponibiliteChargement extends DisponibiliteState {
  const DisponibiliteChargement();
}

/// La disponibilité est calculée ; [dixiemes] est nul si elle ne peut pas l'être.
final class DisponibilitePret extends DisponibiliteState {
  const DisponibilitePret({
    required this.requis,
    required this.marche,
    required this.dixiemes,
    this.trs,
  });

  final Duration requis;
  final Duration marche;
  final int? dixiemes;
  final Trs? trs;

  @override
  List<Object?> get props => [requis, marche, dixiemes, trs];
}
