import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:application_mobile_mariage/features/catalogue/data/faux_catalogue_repository.dart';
import 'package:application_mobile_mariage/features/catalogue/domain/salle.dart';
import 'package:application_mobile_mariage/features/catalogue/presentation/catalogue_providers.dart';
import 'package:application_mobile_mariage/features/salle_detail/presentation/salle_detail_page.dart';
import 'package:application_mobile_mariage/features/salle_detail/presentation/salle_detail_route.dart';
import 'package:application_mobile_mariage/l10n/generated/app_localizations.dart';

void main() {
  const salleTest = Salle(
    id: 'salle-45',
    nom: 'Salle de test',
    ville: 'Liège',
    description: 'Description provenant du repository.',
    capacite: 100,
    prixJournalierEnCentimes: 50000,
  );

  Widget construireApplication({
    required String salleId,
    required List<Salle> salles,
  }) {
    return ProviderScope(
      overrides: [
        catalogueRepositoryProvider.overrideWithValue(
          FauxCatalogueRepository(salles: salles),
        ),
      ],
      child: MaterialApp(
        // Configuration des traductions FR/NL/EN.
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('fr'),

        home: SalleDetailRoute(salleId: salleId, onReserver: (_) {}),
      ),
    );
  }

  testWidgets('charge la fiche depuis le repository avec son identifiant', (
    tester,
  ) async {
    await tester.pumpWidget(
      construireApplication(salleId: 'salle-45', salles: [salleTest]),
    );

    await tester.pumpAndSettle();

    // Vérifie que le chargement a produit la fiche.
    expect(find.byType(SalleDetailPage), findsOneWidget);

    // Vérifie que la route a récupéré la bonne salle.
    final fiche = tester.widget<SalleDetailPage>(find.byType(SalleDetailPage));

    expect(fiche.salle.id, 'salle-45');
    expect(fiche.salle.nom, 'Salle de test');
    expect(fiche.salle.ville, 'Liège');
    expect(fiche.salle.description, 'Description provenant du repository.');
  });

  testWidgets('affiche un état introuvable pour une salle absente', (
    tester,
  ) async {
    await tester.pumpWidget(
      construireApplication(salleId: 'salle-inexistante', salles: [salleTest]),
    );

    await tester.pumpAndSettle();

    expect(
      find.text(
        'Cette salle est introuvable '
        'ou n’est plus publiée.',
      ),
      findsOneWidget,
    );

    expect(find.byType(SalleDetailPage), findsNothing);
  });

  testWidgets('charge uniquement la salle correspondant au bon identifiant', (
    tester,
  ) async {
    const autreSalle = Salle(
      id: 'autre-salle',
      nom: 'Autre salle',
      ville: 'Namur',
      description: 'Une autre description.',
      capacite: 50,
      prixJournalierEnCentimes: 30000,
    );

    await tester.pumpWidget(
      construireApplication(
        salleId: 'autre-salle',
        salles: [salleTest, autreSalle],
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byType(SalleDetailPage), findsOneWidget);

    final fiche = tester.widget<SalleDetailPage>(find.byType(SalleDetailPage));

    // Vérifie que la route a chargé l'autre salle.
    expect(fiche.salle.id, 'autre-salle');
    expect(fiche.salle.nom, 'Autre salle');
    expect(fiche.salle.ville, 'Namur');

    // Ce n'est pas la première salle du repository.
    expect(fiche.salle.id, isNot('salle-45'));
  });
}
