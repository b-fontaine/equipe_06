// Point d'entrée : configure l'injection de dépendances, puis lance l'interface.
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/di/injection.dart';

void main() {
  configurerDependances();
  // L'application est le tableau de bord TRS. L'exemple `jets` reste disponible de côté :
  // flutter run -d chrome --dart-define=EXEMPLE_JETS=true
  runApp(const App(accueilTrs: !bool.fromEnvironment('EXEMPLE_JETS')));
}
