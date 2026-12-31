/// Position géographique d'une salle publiée.
///
/// Les coordonnées proviendront du backend lorsque
/// l'intégration sera disponible.
class PositionSalle {
  const PositionSalle({
    required this.salleId,
    required this.latitude,
    required this.longitude,
  });

  final String salleId;
  final double latitude;
  final double longitude;
}
