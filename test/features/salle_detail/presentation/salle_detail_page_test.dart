import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

import 'package:application_mobile_mariage/features/catalogue/domain/salle.dart';
import 'package:application_mobile_mariage/features/reservation/domain/jour_reservation.dart';
import 'package:application_mobile_mariage/features/reservation/presentation/reservation_demarrage_page.dart';
import 'package:application_mobile_mariage/features/salle_detail/presentation/calendrier_disponibilites.dart';
import 'package:application_mobile_mariage/features/salle_detail/presentation/salle_detail_page.dart';
import 'package:application_mobile_mariage/l10n/generated/app_localizations.dart';

void main() {
  const salleTest = Salle(
    id: 'salle-test-45',
    nom: 'Le Jardin des Fêtes',
    ville: 'Liège',
    description: 'Une belle salle pour vos événements.',
    capacite: 120,
    prixJournalierEnCentimes: 45000,
  );

  Widget construireApplication(
    Widget page, {
    Locale locale = const Locale('fr'),
  }) {
    return MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: page,
    );
  }

  void agrandirFenetre(WidgetTester tester) {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1.0;

    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  testWidgets('affiche les informations publiques et le prix localisé', (
    tester,
  ) async {
    agrandirFenetre(tester);

    await tester.pumpWidget(
      construireApplication(
        SalleDetailPage(salle: salleTest, onReserver: (_) {}),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Le Jardin des Fêtes'), findsOneWidget);

    expect(find.text('Liège'), findsOneWidget);

    expect(find.text('120 personnes'), findsOneWidget);

    final prixFrancais = NumberFormat.simpleCurrency(
      locale: 'fr',
      name: 'EUR',
    ).format(450);

    expect(find.text(prixFrancais), findsOneWidget);

    expect(find.text('Une belle salle pour vos événements.'), findsOneWidget);

    expect(find.byType(CalendrierDisponibilites), findsOneWidget);

    expect(find.text('Réserver'), findsOneWidget);
  });

  testWidgets('localise le prix en anglais', (tester) async {
    agrandirFenetre(tester);

    await tester.pumpWidget(
      construireApplication(
        SalleDetailPage(salle: salleTest, onReserver: (_) {}),
        locale: const Locale('en'),
      ),
    );

    await tester.pumpAndSettle();

    final prixAnglais = NumberFormat.simpleCurrency(
      locale: 'en',
      name: 'EUR',
    ).format(450);

    expect(find.text(prixAnglais), findsOneWidget);
  });

  testWidgets('affiche les dates renseignées avec une date localisée', (
    tester,
  ) async {
    agrandirFenetre(tester);

    await tester.pumpWidget(
      construireApplication(
        SalleDetailPage(
          salle: salleTest,
          joursDeclares: [
            JourReservation.parse('2027-01-15'),
            JourReservation.parse('2027-01-22'),
          ],
          onReserver: (_) {},
        ),
      ),
    );

    await tester.pumpAndSettle();

    final calendrier = tester.widget<CalendrierDisponibilites>(
      find.byType(CalendrierDisponibilites),
    );

    expect(
      calendrier.joursDeclares.map((jour) => jour.valeur),
      containsAll(['2027-01-15', '2027-01-22']),
    );

    expect(
      find.text('Dates renseignées — disponibilité à confirmer'),
      findsOneWidget,
    );

    expect(find.byType(Chip), findsNothing);

    // Sélectionner le 15 janvier.
    await tester.tap(
      find.descendant(
        of: find.byType(CalendrierDisponibilites),
        matching: find.text('15'),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.textContaining('15 janvier 2027'), findsOneWidget);

    expect(find.textContaining('2027-01-15'), findsNothing);

    expect(find.text('Disponible'), findsNothing);
  });

  testWidgets('affiche Disponibilités non renseignées si la liste est vide', (
    tester,
  ) async {
    agrandirFenetre(tester);

    await tester.pumpWidget(
      construireApplication(
        SalleDetailPage(
          salle: salleTest,
          joursDeclares: const [],
          onReserver: (_) {},
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byType(CalendrierDisponibilites), findsOneWidget);

    expect(find.text('Disponibilités non renseignées'), findsOneWidget);

    expect(find.text('Réserver'), findsOneWidget);
  });

  testWidgets('conserve la salle lors du passage vers Réserver', (
    tester,
  ) async {
    Salle? salleRecue;

    await tester.pumpWidget(
      construireApplication(
        SalleDetailPage(
          salle: salleTest,
          onReserver: (salle) {
            salleRecue = salle;
          },
        ),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('Réserver'));
    await tester.pump();

    expect(salleRecue, same(salleTest));

    expect(salleRecue?.id, 'salle-test-45');
  });

  testWidgets('ouvre la préparation de réservation avec la bonne salle', (
    tester,
  ) async {
    await tester.pumpWidget(
      construireApplication(
        Builder(
          builder: (context) {
            return SalleDetailPage(
              salle: salleTest,
              onReserver: (salle) {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ReservationDemarragePage(salle: salle),
                  ),
                );
              },
            );
          },
        ),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('Réserver'));
    await tester.pumpAndSettle();

    expect(find.text('Préparer une réservation'), findsOneWidget);

    expect(find.text('Le Jardin des Fêtes'), findsOneWidget);

    expect(find.text('Liège'), findsOneWidget);
  });
}
