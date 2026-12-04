import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/faux_catalogue_repository.dart';
import '../domain/catalogue_repository.dart';
import '../domain/salle.dart';

final catalogueRepositoryProvider = Provider<CatalogueRepository>(
  (ref) => FauxCatalogueRepository(),
);

final sallesPublieesProvider = FutureProvider<List<Salle>>(
  (ref) => ref.watch(catalogueRepositoryProvider).listerSallesPubliees(),
);
