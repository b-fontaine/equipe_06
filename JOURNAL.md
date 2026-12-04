# Journal de l'équipe

Ce fichier garde la mémoire du projet : où l'on en est, ce que l'on a décidé et ce que l'on a appris. Il est écrit pour quelqu'un qui aurait tout oublié : vous dans quelques semaines, ou un coéquipier absent. Le gardien du harnais le tient à jour. Aucun nom complet, aucune adresse, aucune donnée réelle : le dépôt est public.

## État courant (à compléter : date et séance)
- Où on en est : équipe n° X, thème à compléter ; état du dépôt et des postes ; PR fusionnées.
- Prochaine étape : à compléter.
- Commandes clés : flutter pub get · dart run build_runner build --delete-conflicting-outputs · flutter test · flutter run -d chrome.
- Décisions : à compléter.
- Reste à faire : à compléter.

## Décisions et apprentissages

Une entrée par décision ou par apprentissage : date, ce qui a été décidé ou appris, pourquoi.

### 04/12/2026 — `unites.dart` et test d'architecture (Claude Code)

- **Travaux.** `lib/core/unites.dart` reste minimal : `secondesParMinute` et `secondesDepuisMinutes` (entiers, sans `double`) ; aucune fonction ajoutée sans besoin identifié. Ajout de `test/architecture/litteraux_domain_test.dart` et du détecteur `test/helpers/litteraux_interdits.dart` : après retrait des commentaires et des chaînes, il repère les nombres isolés `60` et `3600` (`60.0` compris) ; le test d'architecture l'applique à tous les fichiers `lib/**/domain/**` et vérifie que son parcours n'est pas vide.
- **Décisions.** Détecteur vérifié sur des chaînes fictives (5 cas), sans modifier le code métier. Pas d'interdiction globale des `double` dans `domain/`.
- **TDD.** RED observé pour le test d'architecture : échec à la compilation (`Method not found: 'litterauxInterdits'`) avant l'écriture du détecteur. Aucune preuve de RED pour `unites_test.dart` (fourni déjà écrit).
- **Résultats (exécution locale).** 163 tests réussis, `flutter analyze` sans problème, `dart format .` sans changement. Aucun fichier `domain/` ne contient `60` ou `3600` à ce jour : les cas fictifs sont donc la preuve que le détecteur fonctionne.
- **Limites.** Chaînes triples et séparateurs `_` non gérés par le détecteur.
- **Apprentissage.** Le garde-fou local refuse toute commande Git mêlant une opération (`merge`, `checkout`…) et le mot `main`, y compris `git merge origin/main` depuis une branche de travail (faux positif, `tool/garde_fou_codex.dart`) ; la fusion a dû être lancée à la main dans le terminal.

