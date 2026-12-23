
import '../../reservation/domain/jour_reservation.dart';

/// Contrat provisoire pour la fiche publique (#45).
///
/// À adapter au contrat définitif de l'issue #40.
/// Une date déclarée n'est pas nécessairement disponible.
abstract interface class DisponibilitesPubliquesRepository {
  Future<List<JourReservation>> listerJoursDeclares(
    String salleId,
  );
}
