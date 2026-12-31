
import '../domain/jour_reservation.dart';
import '../domain/reservation_repository.dart';

/// Simulation en mémoire du contrat de réservation #45.
///
/// L'instance représente un compte fictif unique.
/// L'authentification réelle et les contrôles d'accès
/// seront assurés par #9 et #41.
class FauxReservationRepository implements ReservationRepository {
  final Map<String, Reservation> _parTentative = {};

  @override
  Future<Reservation> demander({
    required String salleId,
    required JourReservation jour,
    required String tentativeId,
  }) async {
    final existante = _parTentative[tentativeId];

    // Répéter une tentative ne crée pas de doublon.
    if (existante != null) {
      if (existante.salleId != salleId ||
          existante.jour != jour) {
        throw const ReservationException(
          ErreurReservation.lectureOuEcritureImpossible,
        );
      }
      return existante;
    }

    final reservation = Reservation(
      id: 'demo-$tentativeId',
      salleId: salleId,
      jour: jour,
      // Uniquement pour la démonstration.
      // Le backend #41 décidera du véritable statut.
      statut: StatutReservation.enAttente,
    );

    _parTentative[tentativeId] = reservation;
    return reservation;
  }

  @override
  Future<List<Reservation>> listerMesReservations() async {
    final liste = _parTentative.values.toList()
      ..sort((a, b) => b.jour.valeur.compareTo(a.jour.valeur));

    return List<Reservation>.unmodifiable(liste);
  }
}
