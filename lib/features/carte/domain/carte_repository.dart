import 'position_salle.dart';

/// Contrat métier remplaçable par le futur backend.
abstract interface class CarteRepository {
  Future<List<PositionSalle>> chargerPositions();
}
