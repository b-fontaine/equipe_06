// Entités de la campagne de mesure : postes, ordres de fabrication et quarts avec leur contenu.
import 'package:equatable/equatable.dart';

import 'arret.dart';
import 'declaration.dart';
import 'quart.dart';

class Poste extends Equatable {
  const Poste({
    required this.id,
    required this.code,
    required this.nom,
    required this.machine,
  });

  final int id;

  /// Code utilisé dans les fichiers CSV (ex. : `P2`).
  final String code;
  final String nom;
  final String machine;

  @override
  List<Object?> get props => [id, code, nom, machine];
}

class OrdreFabrication extends Equatable {
  const OrdreFabrication({
    required this.id,
    required this.numero,
    required this.produit,
    required this.quantiteLancee,
    required this.tempsCycleIdealS,
  });

  final int id;
  final String numero;
  final String produit;
  final int quantiteLancee;

  /// Temps de cycle idéal, en secondes (le goulot de la ligne).
  final int tempsCycleIdealS;

  @override
  List<Object?> get props => [
    id,
    numero,
    produit,
    quantiteLancee,
    tempsCycleIdealS,
  ];
}

/// Un quart d'un poste, avec ses arrêts et ses déclarations.
class FicheQuart extends Equatable {
  const FicheQuart({
    required this.id,
    required this.posteId,
    required this.quart,
    required this.arrets,
    required this.declarations,
  });

  final int id;
  final int posteId;
  final Quart quart;
  final List<Arret> arrets;
  final List<Declaration> declarations;

  @override
  List<Object?> get props => [id, posteId, quart, arrets, declarations];
}

class Campagne extends Equatable {
  const Campagne({
    required this.postes,
    required this.ordres,
    required this.fiches,
  });

  final List<Poste> postes;
  final List<OrdreFabrication> ordres;

  /// Triées par début de quart.
  final List<FicheQuart> fiches;

  /// Vue réduite à un poste (ce que voit un opérateur).
  Campagne pourPoste(int posteId) => Campagne(
    postes: postes,
    ordres: ordres,
    fiches: [
      for (final f in fiches)
        if (f.posteId == posteId) f,
    ],
  );

  @override
  List<Object?> get props => [postes, ordres, fiches];
}
