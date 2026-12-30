import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/sallio_theme.dart';
import 'features/mes_salles/presentation/mes_salles_page.dart';
import 'l10n/generated/app_localizations.dart';

void main() {
  runApp(const ProviderScope(child: MesSallesDemo()));
}

class MesSallesDemo extends StatelessWidget {
  const MesSallesDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sallio — Mes salles',
      debugShowCheckedModeBanner: false,
      theme: SallioTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const MesSallesPage(),
    );
  }
}
