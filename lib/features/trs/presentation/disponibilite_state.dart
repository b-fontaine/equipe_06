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

/// La lecture a échoué (quart introuvable, base indisponible).
final class DisponibiliteErreur extends DisponibiliteState {
  const DisponibiliteErreur(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

/// La disponibilité est calculée ; [dixiemes] est nul si elle ne peut pas l'être.
final class DisponibilitePret extends DisponibiliteState {
  const DisponibilitePret({
    required this.requis,
    required this.marche,
    required this.dixiemes,
    required this.trs,
  });

  final Duration requis;
  final Duration marche;
  final int? dixiemes;
  final Trs trs;

  @override
  List<Object?> get props => [requis, marche, dixiemes, trs];
}
