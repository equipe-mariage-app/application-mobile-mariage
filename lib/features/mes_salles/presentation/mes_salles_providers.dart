import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/faux_mes_salles_repository.dart';
import '../domain/annonce_proprietaire.dart';
import '../domain/mes_salles_repository.dart';

final mesSallesRepositoryProvider = Provider<MesSallesRepository>(
  (ref) => FauxMesSallesRepository(),
);

final mesSallesProvider = FutureProvider<List<AnnonceProprietaire>>((ref) {
  return ref.watch(mesSallesRepositoryProvider).listerMesSalles();
});
