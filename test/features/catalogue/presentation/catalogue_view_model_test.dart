import 'dart:async';

import 'package:application_mobile_mariage/features/catalogue/data/faux_catalogue_repository.dart';
import 'package:application_mobile_mariage/features/catalogue/domain/catalogue_repository.dart';
import 'package:application_mobile_mariage/features/catalogue/domain/salle.dart';
import 'package:application_mobile_mariage/features/catalogue/presentation/catalogue_providers.dart';
import 'package:application_mobile_mariage/features/catalogue/presentation/catalogue_view_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _RepositoryPilotable implements CatalogueRepository {
  final lectures = <Completer<List<Salle>>>[];

  @override
  Future<List<Salle>> listerSallesPubliees() {
    final lecture = Completer<List<Salle>>();
    lectures.add(lecture);
    return lecture.future;
  }

  @override
  Future<Salle?> trouverSallePubliee(String id) async => null;
}

void main() {
  late _RepositoryPilotable repository;
  late ProviderContainer container;

  setUp(() {
    repository = _RepositoryPilotable();
    container = ProviderContainer(
      overrides: [catalogueRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
  });

  test('affiche le chargement puis une liste vide', () async {
    expect(container.read(catalogueViewModelProvider).isLoading, isTrue);

    repository.lectures.single.complete(const []);
    expect(await container.read(catalogueViewModelProvider.future), isEmpty);
  });

  test('transmet les salles retournées par le repository', () async {
    final chargement = container.read(catalogueViewModelProvider.future);
    final salles = FauxCatalogueRepository.sallesDeDemonstration;
    repository.lectures.single.complete(salles);

    expect(await chargement, salles);
  });

  test('expose une erreur et recharge sur demande', () async {
    final chargement = container.read(catalogueViewModelProvider.future);
    final verification = expectLater(
      chargement,
      throwsA(isA<LectureCatalogueException>()),
    );
    repository.lectures.single.completeError(const LectureCatalogueException());
    await verification;

    expect(container.read(catalogueViewModelProvider).hasError, isTrue);
    expect(repository.lectures, hasLength(1));

    container.read(catalogueViewModelProvider.notifier).reessayer();
    final relance = container.read(catalogueViewModelProvider.future);
    expect(container.read(catalogueViewModelProvider).isLoading, isTrue);

    final salles = FauxCatalogueRepository.sallesDeDemonstration;
    repository.lectures.last.complete(salles);
    expect(await relance, salles);
    expect(repository.lectures, hasLength(2));
  });
}
