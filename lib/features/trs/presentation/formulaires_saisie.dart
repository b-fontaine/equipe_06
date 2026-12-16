// Boîtes de dialogue de saisie : arrêt, ticket, déclaration, quart et ordre de fabrication.
import 'package:material_ui/material_ui.dart';

import '../../../core/heure_de_paris.dart';
import '../domain/entities/arret.dart';
import '../domain/entities/campagne.dart';
import '../domain/entities/declaration.dart';
import '../domain/entities/quart.dart';
import 'campagne_cubit.dart';
import 'vue_campagne.dart';

/// Formulaire qui reste ouvert et affiche le motif tant que la saisie est refusée.
class _Formulaire extends StatefulWidget {
  const _Formulaire({
    required this.titre,
    required this.champs,
    required this.enregistrer,
  });

  final String titre;
  final List<Widget> champs;

  /// Renvoie le motif du refus, ou nul si c'est enregistré.
  final Future<String?> Function() enregistrer;

  @override
  State<_Formulaire> createState() => _FormulaireState();
}

class _FormulaireState extends State<_Formulaire> {
  final _cle = GlobalKey<FormState>();
  String? _motif;
  bool _enCours = false;

  Future<void> _valider() async {
    if (_enCours || !_cle.currentState!.validate()) return;
    setState(() => _enCours = true);
    final motif = await widget.enregistrer();
    if (!mounted) return;
    if (motif == null) return Navigator.pop(context);
    setState(() {
      _motif = motif;
      _enCours = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;
    return AlertDialog(
      title: Text(widget.titre),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _cle,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final champ in widget.champs)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: champ,
                  ),
                if (_motif case final motif?)
                  Semantics(
                    liveRegion: true,
                    child: Text(motif, style: TextStyle(color: couleurs.error)),
                  ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: _enCours ? null : _valider,
          child: const Text('Enregistrer'),
        ),
      ],
    );
  }
}

Future<void> _ouvrir(
  BuildContext context,
  String titre,
  List<Widget> champs,
  Future<String?> Function() enregistrer,
) => showDialog(
  context: context,
  builder: (_) =>
      _Formulaire(titre: titre, champs: champs, enregistrer: enregistrer),
);

Widget _texte(
  String libelle,
  String initial,
  ValueChanged<String> surSaisie, {
  String? aide,
  String? Function(String)? controle,
}) => TextFormField(
  initialValue: initial,
  decoration: InputDecoration(
    labelText: libelle,
    helperText: aide,
    helperMaxLines: 2,
    border: const OutlineInputBorder(),
  ),
  onChanged: surSaisie,
  validator: (v) => controle?.call((v ?? '').trim()),
);

Widget _entier(
  String libelle,
  int? initial,
  ValueChanged<int> surSaisie, {
  String? aide,
}) => _texte(
  libelle,
  initial?.toString() ?? '',
  (v) {
    if (int.tryParse(v.trim()) case final n?) surSaisie(n);
  },
  aide: aide,
  controle: (v) => RegExp(r'^\d{1,7}$').hasMatch(v)
      ? null
      : 'Un nombre entier, sans signe ni virgule.',
);

final _formatHeure = RegExp(r'^([01]?\d|2[0-3])[:hH]([0-5]\d)$');

Widget _heure(String libelle, String initial, ValueChanged<String> surSaisie) =>
    _texte(
      libelle,
      initial,
      surSaisie,
      controle: (v) =>
          _formatHeure.hasMatch(v) ? null : 'Une heure comme 13:30.',
    );

(int, int) _lireHeure(String texte) {
  final m = _formatHeure.firstMatch(texte.trim())!;
  return (int.parse(m[1]!), int.parse(m[2]!));
}

/// Premier instant du quart où une horloge à Paris affiche cette heure ; nul s'il n'y en a pas.
DateTime? instantDansLeQuart(Quart quart, int heure, int minute) {
  for (
    var t = quart.debutUtc;
    t.isBefore(quart.finUtc);
    t = t.add(const Duration(minutes: 1))
  ) {
    final paris = versParis(t);
    if (paris.hour == heure && paris.minute == minute) return t;
  }
  return null;
}

/// Ajoute un arrêt à [fiche], ou modifie [existant].
Future<void> saisirArret(
  BuildContext context,
  CampagneCubit cubit,
  FicheQuart fiche, [
  Arret? existant,
]) {
  var categorie = existant?.categorie ?? CategorieArret.panne;
  final heureInitiale = heureDeParis(
    existant?.debutUtc ?? fiche.quart.debutUtc,
  );
  var heure = heureInitiale;
  var dureeMin = existant?.finUtc.difference(existant.debutUtc).inMinutes ?? 0;
  var commentaire = existant?.commentaire ?? '';
  var ticket = existant?.ticketGmao ?? '';
  return _ouvrir(
    context,
    existant == null ? 'Ajouter un arrêt' : 'Modifier l’arrêt',
    [
      DropdownButtonFormField<CategorieArret>(
        initialValue: categorie,
        isExpanded: true,
        decoration: const InputDecoration(
          labelText: 'Catégorie',
          border: OutlineInputBorder(),
        ),
        items: [
          for (final c in CategorieArret.values)
            DropdownMenuItem(
              value: c,
              child: Text(
                '${libelleCategorie(c)}${c.planifie ? ' (planifié)' : ''}',
              ),
            ),
        ],
        onChanged: (c) => categorie = c!,
      ),
      _heure('Heure de début (Paris)', heure, (v) => heure = v),
      _entier(
        'Durée (minutes)',
        existant == null ? null : dureeMin,
        (n) => dureeMin = n,
      ),
      _texte(
        'Commentaire',
        commentaire,
        (v) => commentaire = v,
        aide: 'Aucun nom de personne dans le commentaire.',
      ),
      _texte(
        'Ticket GMAO (facultatif)',
        ticket,
        (v) => ticket = v,
        aide: 'Référence de maintenance, pour une panne.',
      ),
    ],
    () async {
      final (h, min) = _lireHeure(heure);
      // Heure inchangée : l'instant exact est gardé (heure répétée, début hors du quart).
      final debut = existant != null && heure == heureInitiale
          ? existant.debutUtc
          : instantDansLeQuart(fiche.quart, h, min);
      if (debut == null) return 'Cette heure n’est pas dans le quart.';
      return cubit.enregistrerArret(
        fiche,
        Arret(
          id: existant?.id,
          categorie: categorie,
          debutUtc: debut,
          finUtc: debut.add(Duration(minutes: dureeMin)),
          commentaire: commentaire.trim(),
          ticketGmao: ticket.trim().isEmpty ? null : ticket.trim(),
        ),
      );
    },
  );
}

/// Rattache la panne [arret] à un ticket GMAO.
Future<void> saisirTicket(
  BuildContext context,
  CampagneCubit cubit,
  FicheQuart fiche,
  Arret arret,
) {
  var ticket = '';
  return _ouvrir(
    context,
    'Régulariser la panne',
    [
      _texte(
        'Ticket GMAO',
        '',
        (v) => ticket = v,
        aide: 'Référence fictive, par exemple GMAO-2001.',
        controle: (v) => v.isEmpty ? 'Le numéro est obligatoire.' : null,
      ),
    ],
    () => cubit.enregistrerArret(
      fiche,
      Arret(
        id: arret.id,
        categorie: arret.categorie,
        debutUtc: arret.debutUtc,
        finUtc: arret.finUtc,
        commentaire: arret.commentaire,
        ticketGmao: ticket.trim(),
      ),
    ),
  );
}

/// Déclare les pièces d'un OF, ou corrige [existante].
Future<void> saisirDeclaration(
  BuildContext context,
  CampagneCubit cubit,
  Campagne campagne,
  FicheQuart fiche, [
  Declaration? existante,
]) {
  var ordre = campagne.ordres.firstWhere(
    (o) => o.id == existante?.ordreId,
    orElse: () => campagne.ordres.last,
  );
  var produites = existante?.piecesProduites ?? 0;
  var rebutees = existante?.piecesRebutees ?? 0;
  return _ouvrir(
    context,
    existante == null ? 'Déclarer des pièces' : 'Corriger la déclaration',
    [
      DropdownButtonFormField<OrdreFabrication>(
        initialValue: ordre,
        isExpanded: true,
        decoration: const InputDecoration(
          labelText: 'Ordre de fabrication',
          border: OutlineInputBorder(),
        ),
        items: [
          for (final o in campagne.ordres)
            DropdownMenuItem(
              value: o,
              child: Text(
                '${o.numero} · ${o.produit} · ${o.tempsCycleIdealS} s',
              ),
            ),
        ],
        onChanged: existante == null ? (o) => ordre = o! : null,
      ),
      _entier(
        'Pièces produites',
        existante?.piecesProduites,
        (n) => produites = n,
        aide: 'Bonnes et rebutées ensemble.',
      ),
      _entier(
        'Pièces rebutées',
        existante?.piecesRebutees,
        (n) => rebutees = n,
      ),
    ],
    () => cubit.enregistrerDeclaration(
      fiche,
      Declaration(
        piecesProduites: produites,
        piecesRebutees: rebutees,
        tempsCycleIdealS: ordre.tempsCycleIdealS,
        ordreId: ordre.id,
      ),
    ),
  );
}

final _formatDate = RegExp(r'^(\d{1,2})/(\d{1,2})/(\d{4})$');

(int, int, int)? _lireDate(String texte) {
  final m = _formatDate.firstMatch(texte.trim());
  if (m == null) return null;
  final (jour, mois, annee) = (
    int.parse(m[1]!),
    int.parse(m[2]!),
    int.parse(m[3]!),
  );
  final date = DateTime.utc(annee, mois, jour);
  // DateTime accepte le 31/02 et le décale : une date décalée n'existe pas.
  return date.month == mois && date.day == jour ? (annee, mois, jour) : null;
}

Future<void> saisirQuart(
  BuildContext context,
  CampagneCubit cubit,
  Campagne campagne,
  int posteId,
) {
  var poste = posteId;
  var date = '';
  var debut = '06:00';
  var fin = '14:00';
  return _ouvrir(
    context,
    'Nouveau quart',
    [
      DropdownButtonFormField<int>(
        initialValue: poste,
        isExpanded: true,
        decoration: const InputDecoration(
          labelText: 'Poste',
          border: OutlineInputBorder(),
        ),
        items: [
          for (final p in campagne.postes)
            DropdownMenuItem(value: p.id, child: Text('${p.id} · ${p.nom}')),
        ],
        onChanged: (p) => poste = p!,
      ),
      _texte(
        'Date (JJ/MM/AAAA)',
        '',
        (v) => date = v,
        aide: 'La campagne occupe déjà le 28/09/2026 au 27/10/2026.',
        controle: (v) =>
            _lireDate(v) == null ? 'Une date comme 28/10/2026.' : null,
      ),
      _heure('Heure de début (Paris)', debut, (v) => debut = v),
      _heure('Heure de fin (Paris)', fin, (v) => fin = v),
    ],
    () {
      final (annee, mois, jour) = _lireDate(date)!;
      final (h1, min1) = _lireHeure(debut);
      final (h2, min2) = _lireHeure(fin);
      // Une fin avant le début est le lendemain matin.
      final lendemain = h2 < h1 || (h2 == h1 && min2 < min1) ? 1 : 0;
      return cubit.creerQuart(
        poste,
        Quart(
          debutUtc: depuisParis(annee, mois, jour, h1, min1),
          finUtc: depuisParis(annee, mois, jour + lendemain, h2, min2),
        ),
      );
    },
  );
}

Future<void> saisirOrdre(BuildContext context, CampagneCubit cubit) {
  var numero = '';
  var produit = '';
  var quantite = 0;
  var cycleS = 0;
  return _ouvrir(
    context,
    'Nouvel ordre de fabrication',
    [
      _texte('Numéro (ex. : OF-500)', '', (v) => numero = v),
      _texte('Produit (ex. : Capteur CT-12)', '', (v) => produit = v),
      _entier('Quantité lancée', null, (n) => quantite = n),
      _entier('Temps de cycle idéal (secondes)', null, (n) => cycleS = n),
    ],
    () => cubit.creerOrdre(
      numero: numero,
      produit: produit,
      quantiteLancee: quantite,
      tempsCycleIdealS: cycleS,
    ),
  );
}
