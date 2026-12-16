/// Conversions entre UTC (stockage et calcul) et l'heure de Paris (saisie et affichage).
///
/// Règle européenne : heure d'été (UTC+2) du dernier dimanche de mars au dernier dimanche
/// d'octobre, à 01:00 UTC ; heure d'hiver (UTC+1) sinon.
library;

DateTime _bascule(int annee, int mois) {
  final dernier = DateTime.utc(annee, mois + 1, 0);
  return DateTime.utc(annee, mois, dernier.day - dernier.weekday % 7, 1);
}

/// Décalage de Paris par rapport à UTC à l'instant [utc].
Duration decalageDeParis(DateTime utc) {
  final ete =
      !utc.isBefore(_bascule(utc.year, 3)) &&
      utc.isBefore(_bascule(utc.year, 10));
  return Duration(hours: ete ? 2 : 1);
}

/// Date et heure lues sur une horloge à Paris, à l'instant [utc].
DateTime versParis(DateTime utc) => utc.add(decalageDeParis(utc));

/// Instant UTC d'une heure lue à Paris. L'heure répétée d'octobre donne la première des deux.
DateTime depuisParis(
  int annee,
  int mois,
  int jour, [
  int heure = 0,
  int minute = 0,
]) {
  final affiche = DateTime.utc(annee, mois, jour, heure, minute);
  final ete = affiche.subtract(const Duration(hours: 2));
  return decalageDeParis(ete).inHours == 2
      ? ete
      : affiche.subtract(const Duration(hours: 1));
}
