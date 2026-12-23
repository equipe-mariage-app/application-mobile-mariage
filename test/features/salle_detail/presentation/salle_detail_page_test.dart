import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:application_mobile_mariage/features/catalogue/domain/salle.dart';
import 'package:application_mobile_mariage/features/reservation/domain/jour_reservation.dart';
import 'package:application_mobile_mariage/features/reservation/presentation/reservation_demarrage_page.dart';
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

  // Configure les traductions pour tous les tests.
  Widget construireApplication(Widget page) {
    return MaterialApp(
      locale: const Locale('fr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: page,
    );
  }

  testWidgets(
    'affiche les informations publiques et la disponibilité inconnue',
    (tester) async {
      await tester.pumpWidget(
        construireApplication(
          SalleDetailPage(salle: salleTest, onReserver: (_) {}),
        ),
      );

      await tester.pumpAndSettle();

      final liste = find.byType(Scrollable).first;

      // Descendre jusqu'au nom de la salle.
      await tester.scrollUntilVisible(
        find.text('Le Jardin des Fêtes'),
        150,
        scrollable: liste,
      );

      expect(find.text('Le Jardin des Fêtes'), findsOneWidget);

      expect(find.text('Liège'), findsOneWidget);

      // Descendre jusqu'à la capacité.
      await tester.scrollUntilVisible(
        find.text('120 personnes'),
        150,
        scrollable: liste,
      );

      expect(find.text('120 personnes'), findsOneWidget);

      // Descendre jusqu'au prix.
      await tester.scrollUntilVisible(
        find.text('450 €'),
        150,
        scrollable: liste,
      );

      expect(find.text('450 €'), findsOneWidget);

      // Descendre jusqu'aux disponibilités.
      await tester.scrollUntilVisible(
        find.text('Disponibilité inconnue'),
        150,
        scrollable: liste,
      );

      expect(find.text('Disponibilité inconnue'), findsOneWidget);

      // Le bouton Réserver reste visible en bas.
      expect(find.text('Réserver'), findsOneWidget);
    },
  );

  testWidgets('affiche les dates déclarées sans les annoncer disponibles', (
    tester,
  ) async {
    await tester.pumpWidget(
      construireApplication(
        SalleDetailPage(
          salle: salleTest,
          joursDeclares: [JourReservation.parse('2027-01-15')],
          onReserver: (_) {},
        ),
      ),
    );

    await tester.pumpAndSettle();

    final liste = find.byType(Scrollable).first;

    await tester.scrollUntilVisible(
      find.text('Disponibilité inconnue'),
      150,
      scrollable: liste,
    );

    expect(find.text('Disponibilité inconnue'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('2027-01-15'),
      150,
      scrollable: liste,
    );

    expect(find.text('2027-01-15'), findsOneWidget);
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
