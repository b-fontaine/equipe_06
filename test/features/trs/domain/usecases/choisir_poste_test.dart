// Choisir le poste de l'opérateur simulé : le poste choisi se lit ensuite, et peut être retiré.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/features/trs/domain/usecases/choisir_identite.dart';

void main() {
  test(
    'le poste choisi est celui de l’opérateur simulé, puis il est retiré',
    () {
      final utilisateur = UtilisateurCourantSimule();
      final choisir = ChoisirPoste(utilisateur);

      choisir(3);
      expect(utilisateur.posteId, 3);

      choisir(null);
      expect(utilisateur.posteId, isNull);
    },
  );
}
