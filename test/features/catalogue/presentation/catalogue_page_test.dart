import 'dart:async';

import 'package:application_mobile_mariage/features/catalogue/data/faux_catalogue_repository.dart';
import 'package:application_mobile_mariage/features/catalogue/domain/catalogue_repository.dart';
import 'package:application_mobile_mariage/features/catalogue/domain/salle.dart';
import 'package:application_mobile_mariage/features/catalogue/presentation/catalogue_page.dart';
import 'package:application_mobile_mariage/features/catalogue/presentation/catalogue_providers.dart';
import 'package:application_mobile_mariage/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _RepositoryDeTest implements CatalogueRepository {
  _RepositoryDeTest(this.charger);

  final Future<List<Salle>> Function() charger;

  @override
  Future<List<Salle>> listerSallesPubliees() => charger();

  @override
  Future<Salle?> trouverSallePubliee(String id) async => null;
}

Future<void> _ouvrirCatalogue(
  WidgetTester tester,
  CatalogueRepository repository, {
  double tailleTexte = 1,
  Locale locale = const Locale('fr'),
}) {
  return tester.pumpWidget(
    ProviderScope(
      overrides: [catalogueRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(tailleTexte)),
          child: child!,
        ),
        home: const CataloguePage(),
      ),
    ),
  );
}

void main() {
  testWidgets('affiche le prix en euros selon la langue du téléphone', (
    tester,
  ) async {
    const salle = Salle(
      id: 'tarif',
      nom: 'Salle de test',
      ville: 'Bruxelles',
      description: 'Un tarif qui comporte des centimes.',
      capacite: 20,
      prixJournalierEnCentimes: 123450,
    );
    final repository = FauxCatalogueRepository(salles: [salle]);

    await _ouvrirCatalogue(tester, repository);
    await tester.pumpAndSettle();
    expect(
      find.textContaining(RegExp(r'^1\s234,50\s€ par jour$')),
      findsOneWidget,
    );

    await _ouvrirCatalogue(
      tester,
      repository,
      locale: const Locale('nl', 'BE'),
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining(RegExp(r'^€\s*1\.234,50 per dag$')),
      findsOneWidget,
    );
  });

  testWidgets('affiche le catalogue vide en néerlandais', (tester) async {
    await _ouvrirCatalogue(
      tester,
      FauxCatalogueRepository(salles: const []),
      locale: const Locale('nl', 'BE'),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sallio-catalogus'), findsOneWidget);
    expect(find.text('Geen zalen gepubliceerd'), findsOneWidget);
    expect(find.text('Aucune salle publiée'), findsNothing);
  });

  testWidgets('affiche le chargement puis une liste vide', (tester) async {
    final lecture = Completer<List<Salle>>();
    await _ouvrirCatalogue(tester, _RepositoryDeTest(() => lecture.future));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Aucune salle publiée'), findsNothing);

    lecture.complete(const []);
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Aucune salle publiée'), findsOneWidget);
  });

  testWidgets('affiche une erreur et recharge via Réessayer', (tester) async {
    final premiereLecture = Completer<List<Salle>>();
    final secondeLecture = Completer<List<Salle>>();
    var tentatives = 0;
    final repository = _RepositoryDeTest(
      () => tentatives++ == 0 ? premiereLecture.future : secondeLecture.future,
    );
    await _ouvrirCatalogue(tester, repository);

    premiereLecture.completeError(const LectureCatalogueException());
    await tester.pumpAndSettle();

    final reessayer = find.widgetWithText(
      TextButton,
      'Impossible de charger le catalogue. Réessayer',
    );
    expect(reessayer, findsOneWidget);
    expect(tentatives, 1);

    await tester.tap(reessayer);
    await tester.pump();
    expect(tentatives, 2);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    secondeLecture.complete(FauxCatalogueRepository.sallesDeDemonstration);
    await tester.pumpAndSettle();
    expect(reessayer, findsNothing);
    expect(find.text('Le Jardin des Fêtes'), findsOneWidget);
  });

  testWidgets('affiche les noms et villes avec le texte agrandi', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await _ouvrirCatalogue(tester, FauxCatalogueRepository(), tailleTexte: 2);
    await tester.pumpAndSettle();

    // Vérifie la première salle.
    final premiereSalle = find.text('Le Jardin des Fêtes');

    expect(premiereSalle, findsOneWidget);
    expect(find.text('Liège'), findsOneWidget);

    // Vérifie que le texte est agrandi à 200 %.
    expect(
      MediaQuery.textScalerOf(tester.element(premiereSalle)).scale(10),
      20,
    );

    // Fait défiler le catalogue jusqu'à la deuxième salle.
    await tester.scrollUntilVisible(
      find.text('L’Atelier des Événements'),
      200,
      scrollable: find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      ),
    );

    await tester.pumpAndSettle();

    // Vérifie la deuxième salle après le défilement.
    expect(find.text('L’Atelier des Événements'), findsOneWidget);
    expect(find.text('Namur'), findsOneWidget);

    // Vérifie qu'aucune erreur Flutter n'a été produite.
    expect(tester.takeException(), isNull);
  });

  testWidgets('combine la recherche et les filtres par type evenement', (
    tester,
  ) async {
    // Deux salles fictives pour ce test.
    const salles = [
      Salle(
        id: 'salle-demo-1',
        nom: 'Jardin des Fêtes',
        ville: 'Liège',
        description: 'Salle avec jardin',
        capacite: 120,
        prixJournalierEnCentimes: 95000,
      ),
      Salle(
        id: 'salle-demo-2',
        nom: 'Atelier des Événements',
        ville: 'Namur',
        description: 'Espace pour séminaires',
        capacite: 40,
        prixJournalierEnCentimes: 45000,
      ),
    ];

    await _ouvrirCatalogue(tester, FauxCatalogueRepository(salles: salles));
    await tester.pumpAndSettle();

    // Sélectionne le filtre Mariage.
    await tester.tap(find.text('Mariage'));
    await tester.pumpAndSettle();

    // Seule la salle adaptée au mariage reste affichée.
    expect(find.text('Jardin des Fêtes'), findsOneWidget);
    expect(find.text('Atelier des Événements'), findsNothing);

    // Combine Mariage avec une recherche sur Namur.
    await tester.enterText(find.byType(TextField), 'Namur');
    await tester.pumpAndSettle();

    // Aucun résultat ne correspond aux deux critères.
    expect(find.text('Aucune salle trouvée'), findsOneWidget);

    // Sélectionne Tous : la recherche sur Namur reste active.
    await tester.tap(find.text('Tous'));
    await tester.pumpAndSettle();

    expect(find.text('Atelier des Événements'), findsOneWidget);
    expect(find.text('Jardin des Fêtes'), findsNothing);
  });

  testWidgets('filtre les salles par ville et par type evenement', (
    tester,
  ) async {
    // Deux salles fictives pour ce test.
    const salles = [
      Salle(
        id: 'salle-demo-1',
        nom: 'Le Jardin des Fêtes',
        ville: 'Liège',
        description: 'Salle avec jardin',
        capacite: 120,
        prixJournalierEnCentimes: 95000,
      ),
      Salle(
        id: 'salle-demo-2',
        nom: 'L’Atelier des Événements',
        ville: 'Namur',
        description: 'Espace pour séminaires',
        capacite: 40,
        prixJournalierEnCentimes: 45000,
      ),
    ];

    await _ouvrirCatalogue(tester, FauxCatalogueRepository(salles: salles));
    await tester.pumpAndSettle();

    // Vérifie la présence du menu des villes.
    final menuVille = find.byType(DropdownButtonFormField<String>);

    expect(menuVille, findsOneWidget);

    // Ouvre le menu et sélectionne Namur.
    await tester.tap(menuVille);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Namur').last);
    await tester.pumpAndSettle();

    // Seule la salle de Namur doit rester.
    expect(find.text('L’Atelier des Événements'), findsOneWidget);
    expect(find.text('Le Jardin des Fêtes'), findsNothing);

    // Combine Namur avec le filtre Mariage.
    await tester.tap(find.text('Mariage'));
    await tester.pumpAndSettle();

    // La salle de Namur n'accepte pas
    // les mariages dans nos données fictives.
    expect(find.text('Aucune salle trouvée'), findsOneWidget);

    // En sélectionnant Tous, la salle
    // de Namur doit réapparaître.
    await tester.tap(find.text('Tous'));
    await tester.pumpAndSettle();

    expect(find.text('L’Atelier des Événements'), findsOneWidget);
  });
}
