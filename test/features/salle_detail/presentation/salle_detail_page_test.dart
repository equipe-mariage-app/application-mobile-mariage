import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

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

  Widget construireApplication(Widget page) {
    return MaterialApp(
      locale: const Locale('fr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: page,
    );
  }

  // Agrandir la fenêtre pour pouvoir tester
  // toute la fiche sans dépendre du défilement.
  void agrandirFenetre(WidgetTester tester) {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1.0;

    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  testWidgets(
    'affiche les informations publiques et la disponibilité inconnue',
    (tester) async {
      agrandirFenetre(tester);

      await tester.pumpWidget(
        construireApplication(
          SalleDetailPage(salle: salleTest, onReserver: (_) {}),
        ),
      );

      await tester.pumpAndSettle();

      // Informations publiques.
      expect(find.text('Le Jardin des Fêtes'), findsOneWidget);

      expect(find.text('Liège'), findsOneWidget);

      expect(find.text('120 personnes'), findsOneWidget);

      expect(find.text('450 €'), findsOneWidget);

      expect(find.text('Une belle salle pour vos événements.'), findsOneWidget);

      // Le calendrier doit être présent.
      expect(find.byType(CalendrierDisponibilites), findsOneWidget);

      // Le statut peut apparaître à plusieurs endroits.
      expect(find.text('Disponibilité inconnue'), findsAtLeastNWidgets(1));

      // Le bouton de réservation reste visible.
      expect(find.text('Réserver'), findsOneWidget);
    },
  );

  testWidgets('affiche les dates renseignées sans annoncer une disponibilité', (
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

    // Le calendrier est affiché.
    expect(find.byType(CalendrierDisponibilites), findsOneWidget);

    final calendrier = tester.widget<CalendrierDisponibilites>(
      find.byType(CalendrierDisponibilites),
    );

    // Le calendrier reçoit les dates renseignées.
    expect(
      calendrier.joursDeclares.map((jour) => jour.valeur),
      containsAll(['2027-01-15', '2027-01-22']),
    );

    // La nouvelle légende est affichée.
    expect(
      find.text('Dates renseignées — disponibilité à confirmer'),
      findsOneWidget,
    );

    // Une date renseignée ne signifie pas
    // qu'elle est libre.
    expect(find.text('Disponible'), findsNothing);

    // Vérifier qu'on n'affiche plus les anciennes
    // étiquettes contenant les dates complètes.
    expect(find.byType(Chip), findsNothing);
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
