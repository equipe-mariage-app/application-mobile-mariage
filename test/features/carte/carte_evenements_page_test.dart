import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:application_mobile_mariage/features/carte/domain/localisation_service.dart';
import 'package:application_mobile_mariage/features/carte/presentation/carte_evenements_page.dart';
import 'package:application_mobile_mariage/features/carte/presentation/localisation_providers.dart';
import 'package:application_mobile_mariage/features/catalogue/data/faux_catalogue_repository.dart';
import 'package:application_mobile_mariage/features/catalogue/presentation/catalogue_providers.dart';
import 'package:application_mobile_mariage/l10n/generated/app_localizations.dart';

class _LocalisationRefusee implements LocalisationService {
  @override
  Future<PositionUtilisateur?> demanderPosition() async => null;
}

class _LocalisationAutorisee implements LocalisationService {
  @override
  Future<PositionUtilisateur?> demanderPosition() async {
    return const PositionUtilisateur(latitude: 50.6326, longitude: 5.5797);
  }
}

Widget _applicationTest(LocalisationService localisation) {
  return ProviderScope(
    overrides: [
      localisationServiceProvider.overrideWithValue(localisation),
      catalogueRepositoryProvider.overrideWithValue(FauxCatalogueRepository()),
    ],
    child: MaterialApp(
      locale: const Locale('fr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Scaffold(body: CarteEvenementsPage(chargerTuiles: false)),
    ),
  );
}

void main() {
  testWidgets('affiche les salles sans demander la localisation', (
    tester,
  ) async {
    await tester.pumpWidget(_applicationTest(_LocalisationRefusee()));
    await tester.pumpAndSettle();

    expect(find.text('Salles disponibles en Belgique'), findsOneWidget);
    expect(find.text('Le Jardin des Fêtes'), findsOneWidget);
    expect(find.text('Le Loft de Bruxelles'), findsOneWidget);
  });

  testWidgets('le refus de localisation laisse la carte utilisable', (
    tester,
  ) async {
    await tester.pumpWidget(_applicationTest(_LocalisationRefusee()));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('map-location-button')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Position indisponible'), findsOneWidget);
    expect(find.text('Le Jardin des Fêtes'), findsOneWidget);
  });

  testWidgets('la localisation acceptee garde les salles visibles', (
    tester,
  ) async {
    await tester.pumpWidget(_applicationTest(_LocalisationAutorisee()));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('map-location-button')));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.my_location), findsWidgets);
    expect(find.text('Le Jardin des Fêtes'), findsOneWidget);
  });
}
