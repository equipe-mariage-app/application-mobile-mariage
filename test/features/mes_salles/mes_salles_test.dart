import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:application_mobile_mariage/features/catalogue/domain/salle.dart';
import 'package:application_mobile_mariage/features/mes_salles/data/faux_mes_salles_repository.dart';
import 'package:application_mobile_mariage/features/mes_salles/domain/annonce_proprietaire.dart';
import 'package:application_mobile_mariage/features/mes_salles/presentation/mes_salles_page.dart';
import 'package:application_mobile_mariage/features/mes_salles/presentation/mes_salles_providers.dart';
import 'package:application_mobile_mariage/features/reservation/domain/jour_reservation.dart';
import 'package:application_mobile_mariage/l10n/generated/app_localizations.dart';

void main() {
  const salleTest = Salle(
    id: 'salle-test-46',
    nom: 'Salle de démonstration',
    ville: 'Liège',
    description: 'Salle pour les événements.',
    capacite: 100,
    prixJournalierEnCentimes: 50000,
  );

  Widget application(FauxMesSallesRepository repository) {
    return ProviderScope(
      overrides: [mesSallesRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const MesSallesPage(),
      ),
    );
  }

  test('le repository permet une publication sans dates', () async {
    final repository = FauxMesSallesRepository();

    await repository.enregistrerAnnonce(
      const AnnonceProprietaire(
        salle: salleTest,
        estPubliee: true,
        joursDeclares: [],
      ),
    );

    final annonces = await repository.listerMesSalles();

    expect(annonces, hasLength(1));
    expect(annonces.first.estPubliee, isTrue);
    expect(annonces.first.joursDeclares, isEmpty);
  });

  test('le repository permet de modifier les dates', () async {
    final repository = FauxMesSallesRepository();

    await repository.enregistrerAnnonce(
      const AnnonceProprietaire(
        salle: salleTest,
        estPubliee: true,
        joursDeclares: [],
      ),
    );

    await repository.enregistrerAnnonce(
      AnnonceProprietaire(
        salle: salleTest,
        estPubliee: true,
        joursDeclares: [JourReservation.parse('2027-02-15')],
      ),
    );

    final annonces = await repository.listerMesSalles();

    expect(annonces, hasLength(1));
    expect(annonces.first.joursDeclares.single.valeur, '2027-02-15');
  });

  testWidgets('affiche une liste vide au premier lancement', (tester) async {
    await tester.pumpWidget(application(FauxMesSallesRepository()));

    await tester.pumpAndSettle();

    expect(find.text('Vous n’avez pas encore créé de salle.'), findsOneWidget);

    expect(find.text('Créer une salle'), findsOneWidget);
  });

  testWidgets('le formulaire refuse les champs vides', (tester) async {
    await tester.pumpWidget(application(FauxMesSallesRepository()));

    await tester.pumpAndSettle();

    // Ouvrir le formulaire.
    await tester.tap(find.text('Créer une salle'));
    await tester.pumpAndSettle();

    // Faire défiler jusqu'au bouton Publier.
    await tester.scrollUntilVisible(
      find.text('Publier la salle'),
      200,
      scrollable: find.byType(Scrollable).first,
    );

    await tester.tap(find.text('Publier la salle'));
    await tester.pumpAndSettle();

    // Remonter pour vérifier le message de validation.
    await tester.scrollUntilVisible(
      find.text('Le nom est obligatoire.'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('Le nom est obligatoire.'), findsOneWidget);
  });
}
