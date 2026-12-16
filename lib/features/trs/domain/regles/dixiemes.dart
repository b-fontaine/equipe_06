// Seul arrondi du TRS : au dixième de point de pourcentage, demis vers le haut.

/// [numerateur] / [denominateur] en dixièmes de point (867 pour 86,7 %), en
/// arithmétique exacte. Nul si le dénominateur n'est pas strictement positif.
/// `BigInt` : sur le web, les produits dépassent la précision des `int`.
int? enDixiemes(BigInt numerateur, BigInt denominateur) {
  if (denominateur <= BigInt.zero) return null;
  return ((numerateur * BigInt.from(2000) + denominateur) ~/
          (denominateur * BigInt.two))
      .toInt();
}
