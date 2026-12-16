import 'dart:js_interop';

@JS('window.open')
external JSAny? _open(String adresse, String cible);

void ouvrirLien(String adresse) => _open(adresse, '_blank');
