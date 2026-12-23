// Annuaire get_it : seul endroit où l'on enregistre les pièces de l'application.
import 'package:get_it/get_it.dart';

import '../../features/jets/data/jets_repository_drift.dart';
import '../../features/jets/data/source_de_hasard_aleatoire.dart';
import '../../features/jets/domain/repositories/jets_repository.dart';
import '../../features/jets/domain/services/source_de_hasard.dart';
import '../../features/jets/domain/usecases/lancer_un_de.dart';
import '../../features/jets/domain/usecases/lire_historique.dart';
import '../../features/jets/domain/usecases/vider_historique.dart';
import '../../features/jets/presentation/jets_cubit.dart';
import '../../features/trs/data/base_essai_fichiers.dart';
import '../../features/trs/data/campagne_repository_drift.dart';
import '../../features/trs/data/lecteur_csv_texte.dart';
import '../../features/trs/data/quarts_repository_drift.dart';
import '../../features/trs/data/quarts_repository_memoire.dart';
import '../../features/trs/domain/repositories/base_essai.dart';
import '../../features/trs/domain/repositories/campagne_repository.dart';
import '../../features/trs/domain/repositories/quarts_repository.dart';
import '../../features/trs/domain/services/lecteur_csv.dart';
import '../../features/trs/domain/usecases/consulter_base_essai.dart';
import '../../features/trs/domain/usecases/consulter_disponibilite.dart';
import '../../features/trs/domain/usecases/creer_ordre.dart';
import '../../features/trs/domain/usecases/creer_poste.dart';
import '../../features/trs/domain/usecases/modifier_ordre.dart';
import '../../features/trs/domain/usecases/modifier_poste.dart';
import '../../features/trs/domain/usecases/supprimer_declaration.dart';
import '../../features/trs/domain/usecases/supprimer_ordre.dart';
import '../../features/trs/domain/usecases/supprimer_poste.dart';
import '../../features/trs/domain/usecases/supprimer_quart.dart';
import '../../features/trs/domain/usecases/creer_quart.dart';
import '../../features/trs/domain/usecases/choisir_identite.dart';
import '../../features/trs/domain/usecases/exporter_trs.dart';
import '../../features/trs/domain/usecases/enregistrer_arret.dart';
import '../../features/trs/domain/usecases/enregistrer_declaration.dart';
import '../../features/trs/domain/usecases/importer_declarations.dart';
import '../../features/trs/domain/usecases/lire_campagne.dart';
import '../../features/trs/domain/usecases/reinitialiser_donnees.dart';
import '../../features/trs/domain/usecases/supprimer_arret.dart';
import '../../features/trs/presentation/base_essai_cubit.dart';
import '../../features/trs/presentation/campagne_cubit.dart';
import '../../features/trs/presentation/disponibilite_cubit.dart';
import '../data/base_de_donnees.dart';
import '../data/horloge_systeme.dart';
import '../domain/roles/utilisateur_courant.dart';
import '../domain/services/horloge.dart';
import '../presentation/role_cubit.dart';

final sl = GetIt.instance;

/// Enregistre toutes les pièces. Les tests peuvent fournir leur base, leur
/// hasard et leur quart.
void configurerDependances({
  BaseDeDonnees? base,
  SourceDeHasard? hasard,
  QuartsRepository? quarts,
}) {
  // Commun : base de données, horloge et utilisateur courant simulé.
  sl.registerLazySingleton<BaseDeDonnees>(
    () => base ?? BaseDeDonnees(),
    dispose: (b) => b.close(),
  );
  sl.registerLazySingleton<Horloge>(HorlogeSysteme.new);
  sl.registerLazySingleton<UtilisateurCourantSimule>(
    UtilisateurCourantSimule.new,
  );
  // Le même objet, vu sous son contrat : le domaine ne connaît que UtilisateurCourant.
  sl.registerLazySingleton<UtilisateurCourant>(
    sl.get<UtilisateurCourantSimule>,
  );
  sl.registerFactory<RoleCubit>(() => RoleCubit(sl()));

  // Feature jets : data, puis domain, puis presentation.
  sl.registerLazySingleton<SourceDeHasard>(
    () => hasard ?? SourceDeHasardAleatoire(),
  );
  sl.registerLazySingleton<JetsRepository>(() => JetsRepositoryDrift(sl()));
  sl.registerFactory<LancerUnDe>(() => LancerUnDe(sl(), sl(), sl()));
  sl.registerFactory<LireHistorique>(() => LireHistorique(sl()));
  sl.registerFactory<ViderHistorique>(() => ViderHistorique(sl(), sl()));
  sl.registerFactory<JetsCubit>(
    () => JetsCubit(
      lancerUnDe: sl(),
      lireHistorique: sl(),
      viderHistorique: sl(),
    ),
  );

  // Feature trs : data, puis domain, puis presentation.
  sl.registerLazySingleton<QuartsRepository>(
    () => quarts ?? QuartsRepositoryMemoire.demonstration(),
  );
  sl.registerFactory<ConsulterDisponibilite>(
    () => ConsulterDisponibilite(sl()),
  );
  sl.registerFactory<DisponibiliteCubit>(
    () => DisponibiliteCubit(consulterDisponibilite: sl()),
  );
  sl.registerLazySingleton<CampagneRepository>(
    () => CampagneRepositoryDrift(sl()),
  );
  sl.registerLazySingleton<LecteurCsv>(LecteurCsvTexte.new);
  sl.registerFactory<LireCampagne>(() => LireCampagne(sl()));
  sl.registerFactory<EnregistrerArret>(
    () => EnregistrerArret(sl(), utilisateur: sl()),
  );
  sl.registerFactory<SupprimerArret>(
    () => SupprimerArret(sl(), utilisateur: sl()),
  );
  sl.registerFactory<EnregistrerDeclaration>(
    () => EnregistrerDeclaration(sl(), utilisateur: sl()),
  );
  sl.registerFactory<CreerQuart>(() => CreerQuart(sl(), utilisateur: sl()));
  sl.registerFactory<CreerOrdre>(() => CreerOrdre(sl(), utilisateur: sl()));
  sl.registerFactory<ImporterDeclarations>(
    () => ImporterDeclarations(sl(), sl(), utilisateur: sl()),
  );
  sl.registerFactory<ChoisirPoste>(
    () => ChoisirPoste(sl<UtilisateurCourantSimule>()),
  );
  sl.registerFactory<ExporterTrs>(() => ExporterTrs(utilisateur: sl()));
  // Base d'essai : consultation réservée au responsable.
  sl.registerLazySingleton<BaseEssai>(BaseEssaiFichiers.new);
  sl.registerFactory<ConsulterBaseEssai>(
    () => ConsulterBaseEssai(sl(), sl(), utilisateur: sl()),
  );
  sl.registerFactory<BaseEssaiCubit>(() => BaseEssaiCubit(consulter: sl()));
  // Gestion (S1) : création, modification et suppression, réservées au responsable.
  sl.registerFactory<CreerPoste>(() => CreerPoste(sl(), utilisateur: sl()));
  sl.registerFactory<ModifierPoste>(
    () => ModifierPoste(sl(), utilisateur: sl()),
  );
  sl.registerFactory<SupprimerPoste>(
    () => SupprimerPoste(sl(), utilisateur: sl()),
  );
  sl.registerFactory<SupprimerQuart>(
    () => SupprimerQuart(sl(), utilisateur: sl()),
  );
  sl.registerFactory<ModifierOrdre>(
    () => ModifierOrdre(sl(), utilisateur: sl()),
  );
  sl.registerFactory<SupprimerOrdre>(
    () => SupprimerOrdre(sl(), utilisateur: sl()),
  );
  sl.registerFactory<SupprimerDeclaration>(
    () => SupprimerDeclaration(sl(), utilisateur: sl()),
  );
  sl.registerFactory<ReinitialiserDonnees>(
    () => ReinitialiserDonnees(sl(), utilisateur: sl()),
  );
  sl.registerFactory<CampagneCubit>(
    () => CampagneCubit(
      lireCampagne: sl(),
      enregistrerArret: sl(),
      supprimerArret: sl(),
      enregistrerDeclaration: sl(),
      creerQuart: sl(),
      creerOrdre: sl(),
      importerDeclarations: sl(),
      creerPoste: sl(),
      modifierPoste: sl(),
      supprimerPoste: sl(),
      supprimerQuart: sl(),
      modifierOrdre: sl(),
      supprimerOrdre: sl(),
      supprimerDeclaration: sl(),
      reinitialiserDonnees: sl(),
    ),
  );
}

/// Disponibilité d'un quart : lu en base si [quartId] est donné (tableau de bord),
/// sinon la source de l'injection (exemple jets et scénarios de test).
DisponibiliteCubit disponibilitePourQuart(int? quartId) => quartId == null
    ? sl<DisponibiliteCubit>()
    : DisponibiliteCubit(
        consulterDisponibilite: ConsulterDisponibilite(
          QuartsRepositoryDrift(sl<BaseDeDonnees>(), quartId: quartId),
        ),
      );
