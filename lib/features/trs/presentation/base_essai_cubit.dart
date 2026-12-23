// Cubit de l'écran « Base de données » : la table affichée et ses lignes.
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/repositories/base_essai.dart';
import '../domain/usecases/consulter_base_essai.dart';

/// [lignes] est nul pendant la lecture ; [erreur] dit pourquoi elle a échoué.
typedef BaseEssaiState = ({
  TableEssai table,
  List<Map<String, String>>? lignes,
  String? erreur,
});

class BaseEssaiCubit extends Cubit<BaseEssaiState> {
  BaseEssaiCubit({required this._consulter})
    : super((table: TableEssai.trs, lignes: null, erreur: null));

  final ConsulterBaseEssai _consulter;

  Future<void> choisir(TableEssai table) async {
    emit((table: table, lignes: null, erreur: null));
    BaseEssaiState suivant;
    try {
      suivant = (table: table, lignes: await _consulter(table), erreur: null);
    } on Exception catch (e) {
      suivant = (table: table, lignes: null, erreur: '$e');
    }
    // Une autre table a pu être choisie, ou l'écran fermé, pendant la lecture.
    if (!isClosed && state.table == table) emit(suivant);
  }
}
