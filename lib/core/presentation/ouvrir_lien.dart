// Ouvre une page du site dans un nouvel onglet (web seulement ; sans effet ailleurs, dont les tests).
export 'ouvrir_lien_vm.dart'
    if (dart.library.js_interop) 'ouvrir_lien_web.dart';
