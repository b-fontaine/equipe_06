// Contrat d'accès à la campagne de mesure enregistrée.
import '../entities/arret.dart';
import '../entities/campagne.dart';
import '../entities/declaration.dart';
import '../entities/quart.dart';

typedef DeclarationDeQuart = ({int quartId, Declaration declaration});

abstract interface class CampagneRepository {
  /// Remplit la base avec la campagne fictive si elle est vide, puis la lit.
  Future<Campagne> lire();

  Future<void> creerQuart(int posteId, Quart quart);

  Future<void> creerOrdre({
    required String numero,
    required String produit,
    required int quantiteLancee,
    required int tempsCycleIdealS,
  });

  /// Ajoute [arret], ou remplace l'arrêt de même identifiant.
  Future<void> enregistrerArret(int quartId, Arret arret);

  Future<void> supprimerArret(int arretId);

  /// Tout ou rien. Une déclaration du même quart et du même OF est remplacée.
  Future<void> enregistrerDeclarations(List<DeclarationDeQuart> lignes);
}
