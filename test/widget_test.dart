import 'package:application_mobile_mariage/app/sallio_app.dart';
import 'package:application_mobile_mariage/features/catalogue/data/faux_catalogue_repository.dart';
import 'package:application_mobile_mariage/features/catalogue/domain/salle.dart';
import 'package:application_mobile_mariage/features/catalogue/presentation/catalogue_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('ouvre le catalogue public avec un repository injecté', (
    tester,
  ) async {
    final repository = FauxCatalogueRepository(
      salles: [
        const Salle(
          id: 'test',
          nom: 'Salle du test',
          ville: 'Bruxelles',
          description: 'Une salle injectée par le test.',
          capacite: 20,
          prixJournalierEnCentimes: 10000,
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [catalogueRepositoryProvider.overrideWithValue(repository)],
        child: const SallioApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Catalogue Sallio'), findsOneWidget);
    expect(find.text('Salle du test'), findsOneWidget);
    expect(find.text('Le Jardin des Fêtes'), findsNothing);
  });
}
