// Contrat d'accès au quart consulté et à ses arrêts.
import '../entities/arret.dart';
import '../entities/declaration.dart';
import '../entities/quart.dart';

typedef QuartObserve = ({
  Quart quart,
  List<Arret> arrets,
  List<Declaration> declarations,
});

abstract interface class QuartsRepository {
  Future<QuartObserve> quartConsulte();
}
