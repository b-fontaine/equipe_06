// Refus d'une saisie par une règle métier ; [motif] est affiché tel quel à l'utilisateur.
class SaisieRefusee implements Exception {
  const SaisieRefusee(this.motif);

  final String motif;

  @override
  String toString() => motif;
}
