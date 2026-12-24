// Tests du DisponibiliteCubit : la suite d'états attendue au chargement.
import 'package:bloc_test/bloc_test.dart';
import 'package:projet_fil_rouge/features/trs/data/quarts_repository_memoire.dart';
import 'package:projet_fil_rouge/features/trs/domain/entities/quart.dart';
import 'package:projet_fil_rouge/features/trs/domain/usecases/consulter_disponibilite.dart';
import 'package:projet_fil_rouge/features/trs/presentation/disponibilite_cubit.dart';
import 'package:projet_fil_rouge/features/trs/presentation/disponibilite_state.dart';

void main() {
  final quart = Quart(
    debutUtc: DateTime.utc(2026, 10, 6, 4),
    finUtc: DateTime.utc(2026, 10, 6, 12),
  );

  blocTest<DisponibiliteCubit, DisponibiliteState>(
    'charger affiche le chargement, puis la disponibilité du quart',
    build: () => DisponibiliteCubit(
      consulterDisponibilite: ConsulterDisponibilite(
        QuartsRepositoryMemoire(quart: quart, arrets: []),
      ),
    ),
    act: (cubit) => cubit.charger(),
    expect: () => const [
      DisponibiliteChargement(),
      DisponibilitePret(
        requis: Duration(hours: 8),
        marche: Duration(hours: 8),
        dixiemes: 1000,
        trs: (performance: 0, performancePlafonnee: false, qualite: 0, trs: 0),
      ),
    ],
  );
}
