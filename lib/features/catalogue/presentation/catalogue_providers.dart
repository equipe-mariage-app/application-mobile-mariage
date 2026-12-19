import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/faux_catalogue_repository.dart';
import '../domain/catalogue_repository.dart';

final catalogueRepositoryProvider = Provider<CatalogueRepository>(
  (ref) => FauxCatalogueRepository(),
);
