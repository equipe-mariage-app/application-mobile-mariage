
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:application_mobile_mariage/core/widgets/sallio_state_views.dart';
void main() {
  // Test 1 : état de chargement
  testWidgets('Affiche le chargement', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SallioLoadingView(
            message: 'Chargement des salles...',
          ),
        ),
      ),
    );

    expect(
      find.byType(CircularProgressIndicator),
      findsOneWidget,
    );

    expect(
      find.text('Chargement des salles...'),
      findsOneWidget,
    );
  });

  // Test 2 : aucune salle trouvée
  testWidgets('Affiche le message de liste vide', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SallioEmptyView(
            title: 'Aucune salle trouvée',
            message: 'Modifie tes filtres.',
          ),
        ),
      ),
    );

    expect(
      find.text('Aucune salle trouvée'),
      findsOneWidget,
    );

    expect(
      find.text('Modifie tes filtres.'),
      findsOneWidget,
    );
  });

  // Test 3 : bouton Réessayer
  testWidgets('Le bouton Réessayer fonctionne', (tester) async {
    int retryCount = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SallioErrorView(
            message: 'Erreur de chargement',
            onRetry: () {
              retryCount++;
            },
          ),
        ),
      ),
    );

    expect(
      find.text('Erreur de chargement'),
      findsOneWidget,
    );

    await tester.tap(find.text('Réessayer'));

    expect(retryCount, 1);
  });
}
