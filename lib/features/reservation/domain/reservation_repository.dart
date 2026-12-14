import 'jour_reservation.dart';

enum StatutReservation { enAttente, confirmee, refusee }

enum ErreurReservation {
  compteActifRequis,
  accesRefuse,
  salleIntrouvable,
  jourIndisponible,
  lectureOuEcritureImpossible,
}

final class ReservationException implements Exception {
  const ReservationException(this.erreur);

  final ErreurReservation erreur;
}

final class Reservation {
  const Reservation({
    required this.id,
    required this.salleId,
    required this.jour,
    required this.statut,
  });

  final String id;
  final String salleId;
  final JourReservation jour;
  final StatutReservation statut;
}

abstract interface class ReservationRepository {
  /// Demande une réservation pour le compte courant.
  ///
  /// Le serveur détermine le statut initial selon la règle métier retenue.
  /// Une relance de la même demande réutilise le même identifiant de tentative.
  /// Un refus ou un échec technique lève [ReservationException].
  Future<Reservation> demander({
    required String salleId,
    required JourReservation jour,
    required String tentativeId,
  });

  /// Retourne les réservations du compte courant, ou une liste vide.
  /// Un refus ou un échec technique lève [ReservationException].
  Future<List<Reservation>> listerMesReservations();
}
