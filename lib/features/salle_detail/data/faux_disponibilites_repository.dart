
import '../../reservation/domain/jour_reservation.dart';
import '../domain/disponibilites_publiques_repository.dart';

/// Données de démonstration uniquement.
/// Ne représentent pas des disponibilités réelles.
class FauxDisponibilitesRepository
    implements DisponibilitesPubliquesRepository {
  FauxDisponibilitesRepository({
    Map<String, List<JourReservation>>? joursParSalle,
  }) : _joursParSalle = joursParSalle ?? _donneesDemo();

  final Map<String, List<JourReservation>> _joursParSalle;

  static Map<String, List<JourReservation>> _donneesDemo() {
    return {
      'salle-demo-1': [
        JourReservation.parse('2027-01-15'),
        JourReservation.parse('2027-01-22'),
        JourReservation.parse('2027-02-06'),
      ],
      'salle-demo-2': [
        JourReservation.parse('2027-01-18'),
        JourReservation.parse('2027-02-12'),
      ],
      'salle-demo-3': [
        JourReservation.parse('2027-01-25'),
      ],
      'salle-demo-4': [
        JourReservation.parse('2027-02-05'),
        JourReservation.parse('2027-02-19'),
      ],
    };
  }

  @override
  Future<List<JourReservation>> listerJoursDeclares(
    String salleId,
  ) async {
    return List<JourReservation>.unmodifiable(
      _joursParSalle[salleId] ?? const [],
    );
  }
}
