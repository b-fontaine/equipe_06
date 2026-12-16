// Quart fictif tenu en mémoire, en attendant les tables de la base.
import '../domain/entities/arret.dart';
import '../domain/entities/declaration.dart';
import '../domain/entities/quart.dart';
import '../domain/repositories/quarts_repository.dart';

class QuartsRepositoryMemoire implements QuartsRepository {
  QuartsRepositoryMemoire({
    required this.quart,
    required this.arrets,
    List<Declaration>? declarations,
  }) : declarations = declarations ?? [];

  /// Quart de démonstration, avec des données fictives.
  factory QuartsRepositoryMemoire.demonstration() {
    final debut = DateTime.utc(2026, 10, 6, 4);
    Arret arret(CategorieArret categorie, int apresMin, int dureeMin) {
      final depart = debut.add(Duration(minutes: apresMin));
      return Arret(
        categorie: categorie,
        debutUtc: depart,
        finUtc: depart.add(Duration(minutes: dureeMin)),
      );
    }

    return QuartsRepositoryMemoire(
      quart: Quart(
        debutUtc: debut,
        finUtc: debut.add(const Duration(hours: 8)),
      ),
      arrets: [
        arret(CategorieArret.pause, 120, 30),
        arret(CategorieArret.panne, 180, 45),
        arret(CategorieArret.changementSerie, 300, 15),
      ],
      declarations: [
        const Declaration(
          piecesProduites: 800,
          piecesRebutees: 20,
          tempsCycleIdealS: 25,
        ),
      ],
    );
  }

  final Quart quart;
  final List<Arret> arrets;
  final List<Declaration> declarations;

  @override
  Future<QuartObserve> quartConsulte() async =>
      (quart: quart, arrets: arrets, declarations: declarations);
}
