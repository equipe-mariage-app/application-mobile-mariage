import 'package:geolocator/geolocator.dart';

import '../domain/localisation_service.dart';

class GeolocatorLocalisationService implements LocalisationService {
  const GeolocatorLocalisationService();

  @override
  Future<PositionUtilisateur?> demanderPosition() async {
    try {
      final actif = await Geolocator.isLocationServiceEnabled();

      if (!actif) {
        return null;
      }

      var permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 10),
        ),
      );

      return PositionUtilisateur(
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } catch (_) {
      // Refus, navigateur non compatible, timeout ou erreur du SDK :
      // la carte doit rester entièrement utilisable.
      return null;
    }
  }
}
