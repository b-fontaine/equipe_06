"""Génère l'atelier d'essai (données inventées) et calcule ses TRS à part, en fractions exactes.

Ce script n'utilise pas le code de l'application : c'est ce qui rend la comparaison utile.
Usage, depuis la racine du dépôt : python test/donnees/generer_atelier.py
"""
import csv
import random
from collections import defaultdict
from datetime import datetime, timedelta, timezone
from fractions import Fraction
from pathlib import Path

random.seed(4)
DOSSIER = Path(__file__).parent / "atelier"
UTC = timezone.utc
CYCLES_S = {"CT-12": 25, "CT-15": 32, "CT-20": 40}
POSTES = [
    ("P1", "Approvisionnement", "Magasin robotisé de composants"),
    ("P2", "Brasage", "Îlot de brasage sélectif"),
    ("P3", "Contrôle visuel", "Station de vision"),
    ("P4", "Vissage", "Cobot de vissage"),
    ("P5", "Étalonnage et test", "Banc d'étalonnage automatique"),
    ("P6", "Conditionnement", "Étiqueteuse et conditionneuse"),
]
MICRO_ARRETS = {
    "P1": ["Bac mal engagé", "Bobine à recharger", "Code-barres illisible"],
    "P2": ["Buse à nettoyer", "Niveau de pâte bas", "Carte mal plaquée"],
    "P3": ["Lentille à nettoyer", "Carte mal posée", "Image floue"],
    "P4": ["Vis coincée", "Embout à changer", "Boîtier de travers"],
    "P5": ["Contact de test encrassé", "Capteur mal inséré", "Mesure à refaire"],
    "P6": ["Rouleau d'étiquettes vide", "Carton mal formé", "Étiquette plissée"],
}
PANNES = {
    "P1": ["Convoyeur bloqué", "Capteur de position en défaut", "Bras du magasin en butée"],
    "P2": ["Défaut de chauffe", "Pompe à pâte bouchée", "Extraction des fumées arrêtée"],
    "P3": ["Éclairage en défaut", "Caméra non détectée"],
    "P4": ["Couple hors tolérance", "Pince du cobot en défaut", "Arrêt d'urgence à réarmer"],
    "P5": ["Sonde de référence en défaut", "Four d'essai trop froid", "Logiciel du banc figé"],
    "P6": ["Tête d'impression en défaut", "Tapis de sortie bloqué"],
}
# Part de rebuts, en pour mille : le contrôle visuel et l'étalonnage écartent le plus de pièces.
REBUTS = {"P3": (12, 38), "P5": (10, 32)}
PLANIFIES = {"pause", "maintenance_preventive", "etalonnage"}


def les_quarts():
    """Trois quarts par jour ouvré du 2 février au 27 mars 2026, puis le samedi 28 mars.

    La dernière nuit est celle du passage à l'heure d'été : elle dure 7 heures.
    """
    jour = datetime(2026, 2, 2, tzinfo=UTC)
    while jour <= datetime(2026, 3, 28, tzinfo=UTC):
        if jour.weekday() < 5 or jour.day == 28 and jour.month == 3:
            for heure in (5, 13, 21):
                debut = jour + timedelta(hours=heure)
                courte = heure == 21 and (jour.month, jour.day) == (3, 28)
                yield debut, debut + timedelta(hours=7 if courte else 8)
        jour += timedelta(days=1)


QUARTS = list(les_quarts())


def les_ordres():
    """OF successifs : un modèle pendant 3 à 7 quarts. Rend les OF de chaque quart."""
    ordres, plan, modele, i = [], defaultdict(list), "CT-12", 0
    while i < len(QUARTS):
        numero = f"OF-2602-{len(ordres) + 1:02}"
        duree = random.randint(3, 7)
        fin = min(i + duree, len(QUARTS))
        partage = fin < len(QUARTS) and random.random() < 0.6
        for q in range(i, fin + partage):
            plan[q].append((numero, modele))
        quantite = duree * 480 * 60 * 85 // 100 // CYCLES_S[modele] // 100 * 100
        ordres.append((numero, f"Capteur {modele}", quantite, CYCLES_S[modele]))
        modele = random.choice([m for m in CYCLES_S if m != modele])
        i = fin
    return ordres, plan


ORDRES, PLAN = les_ordres()
ticket = 3100


def nouveau_ticket(oubli=True):
    """Un ticket sur dix est oublié : l'application doit lister ces pannes."""
    global ticket
    if oubli and random.random() < 0.1:
        return ""
    ticket += 1
    return f"GMAO-{ticket}"


def les_arrets():
    """Arrêts par (poste, quart) : (début, fin, catégorie, commentaire, ticket), sans chevauchement."""
    arrets = defaultdict(list)

    def poser(poste, q, debut_min, duree_min, categorie, commentaire="", billet=""):
        debut = QUARTS[q][0] + timedelta(minutes=debut_min)
        fin = debut + timedelta(minutes=duree_min)
        # Un arrêt à cheval sur deux quarts qui se suivent est noté dans les deux.
        concernes = [
            i for i in (q, q + 1)
            if i < len(QUARTS) and debut < QUARTS[i][1] and fin > QUARTS[i][0]
        ]
        if any(d < fin and f > debut for i in concernes for d, f, *_ in arrets[poste, i]):
            return
        for i in concernes:
            arrets[poste, i].append((debut, fin, categorie, commentaire, billet))

    for q, (debut, fin) in enumerate(QUARTS):
        duree = int((fin - debut).total_seconds()) // 60
        for n, (poste, _, _) in enumerate(POSTES):
            if (q, poste) in ENTIERS:
                poser(poste, q, 0, duree, *ENTIERS[q, poste])
                continue
            poser(poste, q, random.randint(190, 220), 30, "pause")
            if poste == "P5" and debut.weekday() == 0 and debut.hour == 5:
                poser(poste, q, 0, 40, "etalonnage", "Étalonnage de la semaine")
            if debut.weekday() == 4 and debut.hour == 13 and debut.isocalendar()[1] % 6 == n:
                poser(poste, q, 360, 90, "maintenance_preventive", "Graissage et contrôle")
            modeles = [m for _, m in PLAN[q]]
            if len(modeles) == 2 and poste in ("P1", "P2", "P4"):
                poser(poste, q, 255, random.randint(10, 20), "changement_serie",
                      f"Passage {modeles[0]} vers {modeles[1]}")
            if random.random() < 0.2:
                longue = random.random() < 0.2
                poser(poste, q, random.randint(30, duree - 20),
                      random.randint(60, 150) if longue else random.randint(8, 45),
                      "panne", random.choice(PANNES[poste]), nouveau_ticket())
            if poste == "P1" and random.random() < 0.3:
                poser(poste, q, random.randint(20, duree - 40), random.randint(6, 25),
                      "attente_matiere", "Bacs en retard du magasin")
            for _ in range(random.randint(1, 4)):
                poser(poste, q, random.randint(5, duree - 10), random.randint(1, 6),
                      "micro_arret", random.choice(MICRO_ARRETS[poste]))
    return arrets


# Quarts entièrement arrêtés, déclarations oubliées et cadences au-dessus de l'idéal.
ENTIERS = {
    (31, "P6"): ("maintenance_preventive", "Révision annuelle"),
    (76, "P2"): ("maintenance_preventive", "Remplacement du bac de brasage"),
    (47, "P1"): ("panne", "Magasin arrêté dans l'attente d'une pièce", "GMAO-3098"),
    (98, "P4"): ("panne", "Bras du cobot à remplacer", "GMAO-3099"),
}
OUBLIS = {(12, "P3"), (40, "P1"), (66, "P6"), (89, "P2"), (110, "P5")}
CADENCES = {(8, "P6"), (53, "P4"), (71, "P3"), (104, "P6")}
ARRETS = les_arrets()


def minutes_dans_le_quart(poste, q):
    """(minutes planifiées, minutes non planifiées), arrêts tronqués aux bornes du quart."""
    debut, fin = QUARTS[q]
    total = [0, 0]
    for d, f, categorie, *_ in ARRETS[poste, q]:
        minutes = int((min(f, fin) - max(d, debut)).total_seconds()) // 60
        total[categorie not in PLANIFIES] += minutes
    return total


def les_declarations():
    declarations = defaultdict(list)
    for q, (debut, fin) in enumerate(QUARTS):
        for poste, _, _ in POSTES:
            if (q, poste) in ENTIERS or (q, poste) in OUBLIS:
                continue
            marche_s = int((fin - debut).total_seconds()) - 60 * sum(minutes_dans_le_quart(poste, q))
            parts = [100] if len(PLAN[q]) == 1 else [55, 45]
            cadence = 105 if (q, poste) in CADENCES else random.randint(74, 95)
            for (numero, modele), part in zip(PLAN[q], parts):
                produites = marche_s * part * cadence // (10000 * CYCLES_S[modele])
                rebutees = produites * random.randint(*REBUTS.get(poste, (2, 12))) // 1000
                declarations[poste, q].append((numero, produites, rebutees))
    return declarations


DECLARATIONS = les_declarations()


def iso(instant):
    return instant.strftime("%Y-%m-%dT%H:%M:%SZ")


def pourcent(valeur):
    """Arrondi au dixième de point, demis vers le haut ; None = non calculable."""
    if valeur is None:
        return "n.c."
    dixiemes = (valeur * 2000 + 1) // 2
    return f"{dixiemes // 10},{dixiemes % 10}"


def trs_attendu(poste, q):
    """Règles 1 à 6 de l'énoncé."""
    debut, fin = QUARTS[q]
    planifie, non_planifie = minutes_dans_le_quart(poste, q)
    requis = int((fin - debut).total_seconds()) // 60 - planifie
    marche = requis - non_planifie
    cycle_s = {numero: cycle for numero, _, _, cycle in ORDRES}
    lignes = DECLARATIONS[poste, q]
    produites = sum(p for _, p, _ in lignes)
    rebutees = sum(r for _, _, r in lignes)
    utile = Fraction(sum(p * cycle_s[numero] for numero, p, _ in lignes), 60)
    if requis == 0:
        d = p = qualite = trs = None
    else:
        d = Fraction(marche, requis)
        p = min(Fraction(1), utile / marche) if marche else Fraction(0)
        qualite = Fraction(produites - rebutees, produites) if produites else Fraction(0)
        trs = d * p * qualite
    return requis, marche, pourcent(d), pourcent(p), pourcent(qualite), pourcent(trs)


def ecrire(nom, colonnes, lignes, separateur=","):
    lignes = list(lignes)
    with open(DOSSIER / nom, "w", encoding="utf-8", newline="") as fichier:
        sortie = csv.writer(fichier, delimiter=separateur, lineterminator="\n")
        sortie.writerow(colonnes)
        sortie.writerows(lignes)
    print(f"{nom} : {len(lignes)} lignes")


CASES = [(poste, q) for q in range(len(QUARTS)) for poste, _, _ in POSTES]
ecrire("postes.csv", ["code", "nom", "machine"], POSTES)
ecrire("ordres.csv", ["numero_of", "produit", "quantite_lancee", "temps_cycle_ideal_s"], ORDRES)
ecrire("quarts.csv", ["debut_utc", "fin_utc"], [(iso(d), iso(f)) for d, f in QUARTS])
ecrire("arrets.csv",
       ["poste", "quart_debut_utc", "debut_utc", "fin_utc", "categorie", "commentaire", "ticket_gmao"],
       [(poste, iso(QUARTS[q][0]), iso(d), iso(f), *reste)
        for poste, q in CASES for d, f, *reste in sorted(ARRETS[poste, q])])
ecrire("declarations.csv",
       ["poste", "quart_debut_utc", "numero_of", "pieces_produites", "pieces_rebutees"],
       [(poste, iso(QUARTS[q][0]), *ligne) for poste, q in CASES for ligne in DECLARATIONS[poste, q]])
ecrire("trs_attendus.csv",
       ["poste", "quart_debut_utc", "requis_min", "marche_min", "disponibilite", "performance", "qualite", "trs"],
       [(poste, iso(QUARTS[q][0]), *trs_attendu(poste, q)) for poste, q in CASES], ";")

pertes = defaultdict(int)
for (poste, q), liste in ARRETS.items():
    debut, fin = QUARTS[q]
    for d, f, categorie, *_ in liste:
        if categorie not in PLANIFIES:
            pertes[categorie] += int((min(f, fin) - max(d, debut)).total_seconds()) // 60
ecrire("pertes_attendues.csv", ["categorie", "minutes"], sorted(pertes.items(), key=lambda p: -p[1]))
