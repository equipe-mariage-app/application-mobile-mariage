import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:application_mobile_mariage/features/profil/presentation/parametres_options_page.dart';
import 'package:application_mobile_mariage/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('ouvre le profil public puis retourne aux parametres', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: ParametresOptionsPage(onPublierSalle: () {})),
        ),
      ),
    );

    await tester.pumpAndSettle();

    final entree = find.text('Voir mon profil public');

    await tester.ensureVisible(entree);
    await tester.tap(entree);
    await tester.pumpAndSettle();

    expect(find.text('Mon profil public'), findsOneWidget);
    expect(find.text('Marcin Tznadel'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    expect(find.text('Paramètres & Options'), findsOneWidget);
  });

  testWidgets('ouvre les conditions generales provisoires', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: ParametresOptionsPage(onPublierSalle: () {})),
        ),
      ),
    );

    await tester.pumpAndSettle();

    final entree = find.text('Conditions générales');

    await tester.ensureVisible(entree);
    await tester.tap(entree);
    await tester.pumpAndSettle();

    expect(find.text('Conditions générales en préparation'), findsOneWidget);
  });
}
