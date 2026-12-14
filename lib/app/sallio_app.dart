import 'package:flutter/material.dart';

import '../core/theme/sallio_theme.dart';
import '../features/catalogue/presentation/catalogue_page.dart';
import '../l10n/generated/app_localizations.dart';

class SallioApp extends StatelessWidget {
  const SallioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sallio',
      debugShowCheckedModeBanner: false,

      // Applique les couleurs et les styles de Sallio.
      theme: SallioTheme.light,

      // Conserve les traductions de l'application.
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,

      // Écran affiché au démarrage.
      home: const CataloguePage(),
    );
  }
}
