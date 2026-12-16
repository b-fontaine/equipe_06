// Les rôles. meneur et joueur sont ceux de l'exemple jets (ses tests ne sont pas modifiés) ;
// responsable et operateur sont ceux du thème B, la TRS de la ligne 4.

enum Role {
  meneur('Meneur'),
  joueur('Joueur'),
  responsable('Responsable'),
  operateur('Opérateur');

  const Role(this.libelle);

  /// Nom affiché à l'écran.
  final String libelle;
}
