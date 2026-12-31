import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/geolocator_localisation_service.dart';
import '../domain/localisation_service.dart';

final localisationServiceProvider = Provider<LocalisationService>(
  (ref) => const GeolocatorLocalisationService(),
);
