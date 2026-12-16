# Fiche de conformité : Ligne 4 TRS (BROUILLON, non validé)
Équipe n° 6 (identifiants GitHub : @legoasduffkillian-cmyk, @evancomaguennou, @Swarty199, @baptoeuf, @KyllianProEtu) · Thème : B · Version : 0 (brouillon) · Date : 16/12/2026
(Dépôt public : aucun nom civil, aucune adresse de courriel dans cette fiche.)

> Brouillon préparé par l'assistant à partir de `PROJET.md`, du `README.md`, de la CI et du cours. Les points « À CONFIRMER » demandent une décision du gardien conformité (@baptoeuf) ou de l'équipe. Dépôt de la v1 : vendredi 18/12/2026.

1. Finalité (une phrase) : calculer le TRS d'un poste de la ligne 4 pour un quart, avec la même formule pour tous et sa décomposition (disponibilité, performance, qualité), pour une campagne de mesure pédagogique.

2. Données traitées : **fictives uniquement** (usine fictive HotVision, 6 postes, 90 quarts par poste du 1er au 30/10/2026, environ 3 000 déclarations et arrêts, graine fixe). Contenu : postes, quarts, OF, pièces produites et rebutées, arrêts (catégorie, durée, commentaire libre), temps de cycle idéaux. Aucun identifiant d'opérateur dans les données métier. Sensibles : non.

3. Personnes concernées : aucune personne réelle. Les six opérateurs de l'usine fictive sont des personnages, désignés par pseudonymes et absents des données métier. En usage réel : opérateurs de la ligne 4 (6 personnes, ligne unique de la fiche usine).

4. Base légale / justification : « données fictives », donc pas de traitement de données personnelles réelles. En usage réel : base légale (art. 6) à déterminer avec le DPO (intérêt légitime probable, À CONFIRMER), information et consultation du CSE à examiner (art. L. 2312-38 du Code du travail, à vérifier).

5. Durée de conservation et date de suppression : une campagne (environ un trimestre), puis export CSV des TRS, archivage du dépôt et arrêt du service. Date de suppression : À CONFIRMER (fin de campagne ou fin du module).

6. Hébergement et sous-traitants : build web publié sur GitHub Pages, public, données fictives uniquement (GitHub, hébergeur américain ; pays et garanties de transfert À CONFIRMER). Stockage local drift/SQLite dans le navigateur, non chiffré. Moteur de rendu CanvasKit embarqué dans le build (`--no-web-resources-cdn`, vérifié dans `.github/workflows/ci.yml`) : pas de requête vers `www.gstatic.com` pour ce moteur. Aucune vérification automatique des autres ressources web : la CI ne cherche pas d'URL externe (À CONFIRMER après la PR qui ajoutera ce contrôle, le cas échéant). Police Inter embarquée (licence SIL OFL 1.1). Fournisseur de modèle d'IA (Claude, Anthropic ; Codex, OpenAI) : outil de développement uniquement, pas de composant d'IA dans l'application livrée.

7. Ce qui part dans les prompts : rien de personnel. Code, documentation et données fictives seulement. À CONFIRMER par chaque membre (aucun nom civil, courriel, secret ni donnée réelle dans les prompts).

8. Décision automatisée (art. 22) : non. Le TRS est un indicateur d'aide à la décision, sans sanction automatique ni effet sur une personne ; il est agrégé par poste et par quart. Humain dans la boucle : le responsable amélioration continue (rôle `responsable`).

9. Rôle AI Act : déployeur d'outils d'IA générative pour le développement ; l'application elle-même n'embarque pas d'IA.
   Classement AI Act, une case : [x] hors champ  [ ] minimal  [ ] obligations de transparence (art. 50)  [ ] haut risque  [ ] interdit
   Justification : est-ce un système d'IA au sens de l'art. 3, point 1 ? Non : le TRS est un calcul déterministe à formule fixe, sans inférence apprise. Vigilance : une analyse par IA des performances individuelles ferait entrer l'outil dans l'annexe III, point 4 (emploi), potentiellement haut risque (à vérifier). Case « minimal » possible selon l'avis du RSSI.

10. Droits : aucune donnée personnelle réelle. En usage réel, accès, rectification et effacement via le responsable de traitement ou le DPO. Dans l'outil, seul le rôle `responsable` corrige et supprime ; la base locale s'efface en vidant les données du site dans le navigateur. Procédure d'effacement documentée : À CONFIRMER.

11. Mesures : minimisation (aucun identifiant d'opérateur), agrégation par poste et par quart jamais par personne, accès par rôle avec garde `RequireRole` et tests de refus : importer, exporter, corriger et supprimer sont réservés au `responsable`, l'`operateur` déclare sur son poste ; la lecture de la campagne (`LireCampagne`) n'a pas de garde (limite connue), journal technique sans nom, consigne « aucun nom dans le commentaire d'arrêt » affichée dans le formulaire ; le jeu de démonstration (`campagne_fictive.dart`) ne remplit aucun commentaire d'arrêt, donc aucun nom à y chercher (revue croisée à noter comme faite par le gardien des données). Import CSV : un seul fichier, taille maximale 200 Ko de caractères (`importer_declarations.dart`), rejet motivé ligne par ligne, aucune donnée réelle. Export CSV réservé au `responsable` ; export CSV réservé au `responsable`. Sur `main`, `exporter_trs.dart` écrit encore le code du poste tel quel, et ce code est saisi librement depuis la PR 31 : un code commençant par `=` pourrait être lu comme une formule par un tableur. La PR 34 (ouverte) neutralise ce code (apostrophe devant `=`, `+`, `-`, `@` ; guillemets autour des séparateurs) : À METTRE À JOUR après sa fusion, en retirant ce risque résiduel de la rubrique 12. Dépôt : contrôle des secrets et des données réelles à chaque PR.

12. Risques résiduels et limites d'usage : « n'utilisez pas cet outil pour évaluer, classer ou sanctionner une personne, ni comme système de pilotage d'atelier (ce n'est pas un MES), ni avec des données réelles d'usine ». Pas d'authentification réelle (utilisateur fictif porteur d'un rôle). Base locale non chiffrée. Dépôt et site publics. Un commentaire libre pourrait contenir un nom malgré la consigne. Export CSV non neutralisé tant que la PR 34 n'est pas fusionnée (rubrique 11). Lecture de la campagne sans garde de rôle. Toute mise en usage réel exige une nouvelle fiche, une nouvelle validation du RSSI et l'information-consultation du CSE.

13. Validation RSSI (enseignant simulant le RSSI) : date : à renseigner ; décision : à renseigner (go / go sous conditions / no-go) ; conditions : à renseigner. Rappel : un « go » ne vaut que pour le périmètre pédagogique à données fictives.
