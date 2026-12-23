import 'dart:js_interop';

import 'package:material_ui/material_ui.dart';

/// [etat] : le JSON attendu par web/ligne4-3d/index.html.
/// [glisse] : trajet total de la souris, qui fait tourner la machine choisie.
Widget? sceneLigne({
  required String etat,
  required ValueNotifier<Offset> glisse,
  required VoidCallback surPrete,
}) => _Scene(etat: etat, glisse: glisse, surPrete: surPrete);

@JS('window')
external _Fenetre get _fenetre;

extension type _Fenetre(JSObject _) implements JSObject {
  external _Adresse get location;
  external void addEventListener(String type, JSFunction ecouteur);
  external void removeEventListener(String type, JSFunction ecouteur);
  external void postMessage(String message, String origine);
}

extension type _Adresse(JSObject _) implements JSObject {
  external String get origin;
}

extension type _Message(JSObject _) implements JSObject {
  external JSAny? get data;
  external String get origin;
}

extension type _Style(JSObject _) implements JSObject {
  external set border(String valeur);
  external set pointerEvents(String valeur);
}

extension type _Cadre(JSObject _) implements JSObject {
  external set src(String valeur);
  external set title(String valeur);
  external _Style get style;
  external _Fenetre? get contentWindow;
}

class _Scene extends StatefulWidget {
  const _Scene({
    required this.etat,
    required this.glisse,
    required this.surPrete,
  });
  final String etat;
  final ValueNotifier<Offset> glisse;
  final VoidCallback surPrete;

  @override
  State<_Scene> createState() => _SceneState();
}

class _SceneState extends State<_Scene> {
  _Cadre? _cadre;
  late final JSFunction _ecouteur = _recevoir.toJS;

  void _recevoir(_Message message) {
    if (message.origin != _fenetre.location.origin) return;
    switch (message.data.dartify()) {
      case 'ligne4-ecoute':
        _envoyer(widget.etat);
      case 'ligne4-prete':
        widget.surPrete();
    }
  }

  void _envoyer(String message) =>
      _cadre?.contentWindow?.postMessage(message, _fenetre.location.origin);

  void _tourner() {
    final Offset(:dx, :dy) = widget.glisse.value;
    _envoyer('{"glisse":[$dx,$dy]}');
  }

  @override
  void initState() {
    super.initState();
    _fenetre.addEventListener('message', _ecouteur);
    widget.glisse.addListener(_tourner);
  }

  @override
  void didUpdateWidget(_Scene ancien) {
    super.didUpdateWidget(ancien);
    if (ancien.etat != widget.etat) _envoyer(widget.etat);
  }

  @override
  void dispose() {
    widget.glisse.removeListener(_tourner);
    _fenetre.removeEventListener('message', _ecouteur);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => HtmlElementView.fromTagName(
    tagName: 'iframe',
    onElementCreated: (element) {
      final cadre = _cadre = _Cadre(element as JSObject)
        ..title = 'Ligne 4 en 3D'
        ..src = 'ligne4-3d/index.html';
      // La souris reste à Flutter : la page défile et les postes restent cliquables.
      cadre.style
        ..border = '0'
        ..pointerEvents = 'none';
    },
  );
}
