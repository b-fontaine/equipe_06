// Contrat d'accès à la campagne de mesure enregistrée.
import '../entities/arret.dart';
import '../entities/campagne.dart';
import '../entities/declaration.dart';
import '../entities/quart.dart';

typedef DeclarationDeQuart = ({int quartId, Declaration declaration});

abstract interface class CampagneRepository {
  /// Remplit la base avec la campagne fictive si elle est vide, puis la lit.
  Future<Campagne> lire();

  /// Efface toute la campagne et recharge la campagne fictive. Tout ou rien.
  Future<void> reinitialiser();

  /// Crée un poste avec sa machine (vide : pas de machine). Renvoie l'identifiant du poste.
  Future<int> creerPoste({
    required String code,
    required String nom,
    required String machine,
  });

  /// Renomme un poste ; une machine vide laisse la machine en place.
  Future<void> modifierPoste(
    int posteId, {
    required String nom,
    required String machine,
  });

  /// Refusé par la base tant que le poste a des quarts.
  Future<void> supprimerPoste(int posteId);

  Future<void> creerQuart(int posteId, Quart quart);

  /// Refusé par la base tant que le quart a des arrêts ou des déclarations.
  Future<void> supprimerQuart(int quartId);

  /// Le numéro d'OF reste fixe.
  Future<void> modifierOrdre(
    int ordreId, {
    required String produit,
    required int quantiteLancee,
    required int tempsCycleIdealS,
  });

  /// Refusé par la base tant qu'une déclaration utilise l'OF.
  Future<void> supprimerOrdre(int ordreId);

  Future<void> supprimerDeclaration(int quartId, int ordreId);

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
