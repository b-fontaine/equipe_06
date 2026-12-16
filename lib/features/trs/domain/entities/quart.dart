// Entité métier : un quart d'un poste, borné par deux instants UTC.
import 'package:equatable/equatable.dart';

class Quart extends Equatable {
  const Quart({required this.debutUtc, required this.finUtc});

  final DateTime debutUtc;
  final DateTime finUtc;

  @override
  List<Object?> get props => [debutUtc, finUtc];
}
