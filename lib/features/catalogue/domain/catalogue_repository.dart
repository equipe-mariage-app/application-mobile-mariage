import 'salle.dart';

abstract interface class CatalogueRepository {
  /// Charge les salles publiées, sans session utilisateur.
  ///
  /// Une liste vide signifie qu’aucune salle n’est publiée.
  /// Une lecture impossible lève [LectureCatalogueException].
  Future<List<Salle>> listerSallesPubliees();

  /// Retourne null si la salle est absente ou indisponible au public.
  ///
  /// Une lecture impossible lève [LectureCatalogueException].
  Future<Salle?> trouverSallePubliee(String id);
}

/// Indique un échec de lecture que la présentation peut traiter et relancer.
class LectureCatalogueException implements Exception {
  const LectureCatalogueException();
}
