import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/salle.dart';
import 'catalogue_providers.dart';

final catalogueViewModelProvider =
    AsyncNotifierProvider<CatalogueViewModel, List<Salle>>(
      CatalogueViewModel.new,
      retry: (retryCount, error) => null,
    );

class CatalogueViewModel extends AsyncNotifier<List<Salle>> {
  @override
  Future<List<Salle>> build() {
    return ref.watch(catalogueRepositoryProvider).listerSallesPubliees();
  }

  void reessayer() => ref.invalidateSelf();
}
