import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../catalogue/domain/salle.dart';
import '../../catalogue/presentation/catalogue_providers.dart';
import '../data/faux_reservation_repository.dart';
import '../domain/reservation_repository.dart';

final reservationRepositoryProvider = Provider<ReservationRepository>(
  (ref) => FauxReservationRepository(),
);

final mesReservationsProvider = FutureProvider<List<Reservation>>((ref) {
  return ref.watch(reservationRepositoryProvider).listerMesReservations();
});

// Réutilise le catalogue existant #29
// pour afficher le nom d'une salle dans l'historique.
final reservationSalleProvider = FutureProvider.family<Salle?, String>((
  ref,
  salleId,
) {
  return ref.watch(catalogueRepositoryProvider).trouverSallePubliee(salleId);
});
