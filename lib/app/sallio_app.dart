
import 'package:flutter/material.dart';

import '../core/theme/sallio_theme.dart';
import '../core/widgets/sallio_bottom_navigation.dart';
import '../features/catalogue/presentation/catalogue_page.dart';
import '../l10n/generated/app_localizations.dart';

class SallioApp extends StatelessWidget {
  const SallioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sallio',
      debugShowCheckedModeBanner: false,
      theme: SallioTheme.light,
      localizationsDelegates:
          AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const _SallioHome(),
    );
  }
}

class _SallioHome extends StatelessWidget {
  const _SallioHome();

  @override
  Widget build(BuildContext context) {
    // Les libellés proviennent maintenant des fichiers ARB.
    final textes = AppLocalizations.of(context);

    return Scaffold(
      body: const CataloguePage(),
      bottomNavigationBar: SallioBottomNavigation(
        selectedTab: SallioTab.explorer,
        showAllTabs: true,
        isOwner: false,
        explorerLabel: textes.navExplorer,
        favorisLabel: textes.navFavorites,
        evenementsLabel: textes.navEvents,
        messagesLabel: textes.navMessages,
        mesSallesLabel: textes.navMyVenues,
        profilLabel: textes.navProfile,
        onTabSelected: (onglet) {
          if (onglet == SallioTab.explorer) {
            return;
          }

          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(textes.screenUnavailable),
              ),
            );
        },
      ),
    );
  }
}
