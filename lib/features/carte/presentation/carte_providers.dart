import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/faux_carte_repository.dart';
import '../domain/carte_repository.dart';
import '../domain/position_salle.dart';

/// Point d'injection du futur repository backend.
final carteRepositoryProvider = Provider<CarteRepository>(
  (ref) => FauxCarteRepository(),
);

/// Positions chargées de manière asynchrone.
final positionsSallesProvider = FutureProvider<List<PositionSalle>>(
  (ref) => ref.watch(carteRepositoryProvider).chargerPositions(),
);
