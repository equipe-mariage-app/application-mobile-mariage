import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:application_mobile_mariage/features/catalogue/domain/salle.dart';
import 'package:application_mobile_mariage/features/reservation/data/faux_reservation_repository.dart';
import 'package:application_mobile_mariage/features/reservation/domain/jour_reservation.dart';
import 'package:application_mobile_mariage/features/reservation/domain/reservation_repository.dart';
import 'package:application_mobile_mariage/features/reservation/presentation/historique_reservations_page.dart';
import 'package:application_mobile_mariage/features/reservation/presentation/reservation_demarrage_page.dart';
import 'package:application_mobile_mariage/features/reservation/presentation/reservation_providers.dart';
import 'package:application_mobile_mariage/l10n/generated/app_localizations.dart';

void main() {
  const salleTest = Salle(
    id: 'salle-test-47',
    nom: 'Salle de test',
    ville: 'Liège',
    description: 'Salle pour les tests.',
    capacite: 100,
    prixJournalierEnCentimes: 45000,
  );

  Widget application(Widget page, FauxReservationRepository repository) {
    return ProviderScope(
      overrides: [reservationRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: page,
      ),
    );
  }

  test('une demande conserve la salle et le jour', () async {
    final repository = FauxReservationRepository();

    final jour = JourReservation.parse('2099-02-15');

    final reservation = await repository.demander(
      salleId: salleTest.id,
      jour: jour,
      tentativeId: 'tentative-1',
    );

    expect(reservation.salleId, salleTest.id);
    expect(reservation.jour, jour);
    expect(reservation.statut, StatutReservation.enAttente);
  });

  test('une répétition de tentative ne crée pas de doublon', () async {
    final repository = FauxReservationRepository();
    final jour = JourReservation.parse('2099-02-15');

    final premiere = await repository.demander(
      salleId: salleTest.id,
      jour: jour,
      tentativeId: 'tentative-unique',
    );

    final deuxieme = await repository.demander(
      salleId: salleTest.id,
      jour: jour,
      tentativeId: 'tentative-unique',
    );

    final historique = await repository.listerMesReservations();

    expect(premiere.id, deuxieme.id);
    expect(historique, hasLength(1));
  });

  test('une tentative réutilisée avec une autre salle est refusée', () async {
    final repository = FauxReservationRepository();
    final jour = JourReservation.parse('2099-02-15');

    await repository.demander(
      salleId: salleTest.id,
      jour: jour,
      tentativeId: 'tentative-2',
    );

    await expectLater(
      repository.demander(
        salleId: 'autre-salle',
        jour: jour,
        tentativeId: 'tentative-2',
      ),
      throwsA(isA<ReservationException>()),
    );
  });

  testWidgets('l historique vide affiche un message', (tester) async {
    await tester.pumpWidget(
      application(
        const HistoriqueReservationsPage(),
        FauxReservationRepository(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text("Vous n'avez encore aucune réservation."), findsOneWidget);
  });

  testWidgets('l historique affiche une demande en attente', (tester) async {
    final repository = FauxReservationRepository();

    await repository.demander(
      salleId: salleTest.id,
      jour: JourReservation.parse('2099-02-15'),
      tentativeId: 'widget-test',
    );

    await tester.pumpWidget(
      application(const HistoriqueReservationsPage(), repository),
    );

    await tester.pumpAndSettle();

    expect(find.text('En attente'), findsOneWidget);
    expect(find.text('À venir'), findsOneWidget);
    expect(find.text(salleTest.id), findsOneWidget);
  });

  testWidgets('le formulaire conserve la salle sélectionnée', (tester) async {
    await tester.pumpWidget(
      application(
        const ReservationDemarragePage(salle: salleTest),
        FauxReservationRepository(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Salle de test'), findsOneWidget);
    expect(find.text('Liège'), findsOneWidget);
    expect(find.text('Choisir un jour'), findsWidgets);
  });

  testWidgets('le formulaire refuse un envoi sans date', (tester) async {
    await tester.pumpWidget(
      application(
        const ReservationDemarragePage(salle: salleTest),
        FauxReservationRepository(),
      ),
    );

    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Envoyer la demande'),
      180,
      scrollable: find.byType(Scrollable).first,
    );

    await tester.tap(find.text('Envoyer la demande'));
    await tester.pump();

    expect(find.text('Veuillez sélectionner une date.'), findsOneWidget);
  });
}
