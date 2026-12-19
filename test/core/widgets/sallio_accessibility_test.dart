import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:application_mobile_mariage/core/widgets/sallio_bottom_navigation.dart';
import 'package:application_mobile_mariage/core/widgets/sallio_venue_card.dart';

void main() {
  // -------------------------------------------------
  // TEST 1 : Carte Sallio avec texte agrandi à 200 %
  // -------------------------------------------------

  testWidgets('SallioVenueCard ne deborde pas avec un texte a 200 %', (
    tester,
  ) async {
    // Simule un petit écran de téléphone.
    await tester.binding.setSurfaceSize(const Size(360, 640));

    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(2)),
            child: child!,
          );
        },
        home: Scaffold(
          body: SingleChildScrollView(
            child: SallioVenueCard(
              name: 'Le Jardin des Fêtes',
              city: 'Liège',
              pricePerDay: 950,
              capacity: 120,
              priceLabel: '950 € par jour',
              capacityLabel: '120 personnes',
              unavailableImageLabel: 'Photo indisponible',
              onTap: () {},
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Vérifie les informations affichées.
    expect(find.text('Le Jardin des Fêtes'), findsOneWidget);

    expect(find.text('Liège'), findsOneWidget);

    expect(find.text('950 € par jour'), findsOneWidget);

    // Vérifie que le texte est agrandi à 200 %.
    final element = tester.element(find.text('Le Jardin des Fêtes'));

    expect(MediaQuery.textScalerOf(element).scale(10), 20);

    // Vérifie qu'aucune erreur de mise en page
    // n'a été produite.
    expect(tester.takeException(), isNull);
  });

  // -------------------------------------------------
  // TEST 2 : Navigation avec texte agrandi à 200 %
  // -------------------------------------------------

  testWidgets('SallioBottomNavigation ne deborde pas a 200 %', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));

    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(2)),
            child: child!,
          );
        },
        home: Scaffold(
          body: const Center(child: Text('Sallio')),
          bottomNavigationBar: SallioBottomNavigation(
            selectedTab: SallioTab.explorer,
            isOwner: true,
            explorerLabel: 'Explorer',
            mesSallesLabel: 'Mes salles',
            profilLabel: 'Profil',
            onTabSelected: (_) {},
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Vérifie la présence des trois onglets.
    expect(find.text('Explorer'), findsOneWidget);

    expect(find.text('Mes salles'), findsOneWidget);

    expect(find.text('Profil'), findsOneWidget);

    // Vérifie que le composant reçoit bien
    // le réglage de texte agrandi à 200 %.
    //
    // NavigationBar peut limiter l'agrandissement
    // de ses libellés, donc on vérifie le composant.
    final element = tester.element(find.byType(SallioBottomNavigation));

    expect(MediaQuery.textScalerOf(element).scale(10), 20);

    expect(tester.takeException(), isNull);
  });

  // -------------------------------------------------
  // TEST 3 : Zones tactiles et libellés accessibles
  // -------------------------------------------------

  testWidgets('La navigation respecte les regles d accessibilite Android', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: SallioBottomNavigation(
            selectedTab: SallioTab.explorer,
            isOwner: true,
            explorerLabel: 'Explorer',
            mesSallesLabel: 'Mes salles',
            profilLabel: 'Profil',
            onTabSelected: (_) {},
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Vérifie que les zones tactiles sont
    // suffisamment grandes pour Android.
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));

    // Vérifie que les boutons possèdent
    // des libellés accessibles.
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

    expect(tester.takeException(), isNull);
  });

  // -------------------------------------------------
  // TEST 4 : Contraste WCAG de la carte Sallio
  // -------------------------------------------------

  testWidgets('SallioVenueCard respecte le contraste WCAG', (tester) async {
    // Active les informations d'accessibilité.
    final semantics = tester.ensureSemantics();

    try {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: SallioVenueCard(
                name: 'Le Jardin des Fêtes',
                city: 'Liège',
                pricePerDay: 950,
                capacity: 120,
                priceLabel: '950 € par jour',
                capacityLabel: '120 personnes',
                unavailableImageLabel: 'Photo indisponible',
                onTap: () {},
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Vérifie le contraste des textes.
      await expectLater(tester, meetsGuideline(textContrastGuideline));

      expect(tester.takeException(), isNull);
    } finally {
      // Libère les ressources d'accessibilité,
      // même si le test échoue.
      semantics.dispose();
    }
  });
}
