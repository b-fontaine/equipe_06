// Entité métier : un quart d'un poste, borné par deux instants UTC.
import 'package:equatable/equatable.dart';

class Quart extends Equatable {
  const Quart({this.id, required this.debutUtc, required this.finUtc});

  /// Identifiant en base ; absent pour un quart fictif tenu en mémoire.
  final int? id;
  final DateTime debutUtc;
  final DateTime finUtc;

  @override
  List<Object?> get props => [id, debutUtc, finUtc];
}
