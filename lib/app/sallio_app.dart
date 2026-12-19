import 'package:flutter/material.dart';

import '../features/catalogue/presentation/catalogue_page.dart';
import '../l10n/generated/app_localizations.dart';

class SallioApp extends StatelessWidget {
  const SallioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Sallio',
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: CataloguePage(),
    );
  }
}
