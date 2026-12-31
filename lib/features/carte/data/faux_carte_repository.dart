import '../domain/carte_repository.dart';
import '../domain/position_salle.dart';

/// Repository de démonstration.
/// À remplacer par une implémentation backend plus tard.
class FauxCarteRepository implements CarteRepository {
  @override
  Future<List<PositionSalle>> chargerPositions() async {
    return const [
      PositionSalle(
        salleId: 'salle-demo-1',
        latitude: 50.6326,
        longitude: 5.5797,
      ),
      PositionSalle(
        salleId: 'salle-demo-2',
        latitude: 50.4674,
        longitude: 4.8718,
      ),
      PositionSalle(
        salleId: 'salle-demo-3',
        latitude: 50.6426,
        longitude: 5.5997,
      ),
      PositionSalle(
        salleId: 'salle-demo-4',
        latitude: 50.8503,
        longitude: 4.3517,
      ),
    ];
  }
}
