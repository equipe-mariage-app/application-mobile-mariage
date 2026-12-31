/// Position approximative de l'utilisateur.
///
/// Modèle indépendant de Flutter et des SDK externes.
class PositionUtilisateur {
  const PositionUtilisateur({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;
}

/// Contrat interchangeable pour la localisation.
///
/// Retourne null si l'utilisateur refuse la permission,
/// si le service est indisponible ou si la position
/// ne peut pas être obtenue.
abstract interface class LocalisationService {
  Future<PositionUtilisateur?> demanderPosition();
}
