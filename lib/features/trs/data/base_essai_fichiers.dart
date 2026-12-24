// La base d'essai, lue dans les fichiers CSV livrés avec l'application.
import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/repositories/base_essai.dart';

class BaseEssaiFichiers implements BaseEssai {
  @override
  Future<String> lire(TableEssai table) async {
    final nom = switch (table) {
      TableEssai.trs => 'trs_attendus',
      TableEssai.arrets => 'arrets',
      TableEssai.declarations => 'declarations',
      TableEssai.ordres => 'ordres',
      TableEssai.postes => 'postes',
    };
    final octets = await rootBundle.load('test/donnees/atelier/$nom.csv');
    return utf8.decode(Uint8List.sublistView(octets));
  }
}
