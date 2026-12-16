// Cubit de l'écran de disponibilité.
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/usecases/consulter_disponibilite.dart';
import 'disponibilite_state.dart';

class DisponibiliteCubit extends Cubit<DisponibiliteState> {
  DisponibiliteCubit({required this._consulterDisponibilite})
    : super(const DisponibiliteChargement());

  final ConsulterDisponibilite _consulterDisponibilite;

  // ponytail: pas d'état d'erreur, la source en mémoire ne peut pas échouer ;
  // en ajouter un avec la source drift.
  Future<void> charger() async {
    emit(const DisponibiliteChargement());
    final d = await _consulterDisponibilite();
    emit(
      DisponibilitePret(
        requis: d.requis,
        marche: d.marche,
        dixiemes: d.dixiemes,
        trs: d.trs,
      ),
    );
  }
}
