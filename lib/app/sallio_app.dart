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
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const _SallioHome(),
    );
  }
}

class _SallioHome extends StatelessWidget {
  const _SallioHome();

  @override
  Widget build(BuildContext context) {
    final langue = Localizations.localeOf(context).languageCode;

    final explorerLabel = switch (langue) {
      'nl' => 'Verkennen',
      'en' => 'Explore',
      _ => 'Explorer',
    };

    final favorisLabel = switch (langue) {
      'nl' => 'Favorieten',
      'en' => 'Favorites',
      _ => 'Favoris',
    };

    final evenementsLabel = switch (langue) {
      'nl' => 'Evenementen',
      'en' => 'Events',
      _ => 'Événements',
    };

    final messagesLabel = switch (langue) {
      'nl' => 'Berichten',
      'en' => 'Messages',
      _ => 'Messages',
    };

    final mesSallesLabel = switch (langue) {
      'nl' => 'Mijn zalen',
      'en' => 'My venues',
      _ => 'Mes salles',
    };

    final profilLabel = switch (langue) {
      'nl' => 'Profiel',
      'en' => 'Profile',
      _ => 'Profil',
    };

    final messageIndisponible = switch (langue) {
      'nl' => 'Dit scherm is nog niet beschikbaar.',
      'en' => 'This screen is not available yet.',
      _ => "Cet écran n'est pas encore disponible.",
    };

    return Scaffold(
      // Catalogue de la feature #29.
      body: const CataloguePage(),

      // Navigation commune de la #28,
      // adaptée aux cinq onglets de Draw.io.
      bottomNavigationBar: SallioBottomNavigation(
        selectedTab: SallioTab.explorer,
        showAllTabs: true,
        isOwner: false,
        explorerLabel: explorerLabel,
        favorisLabel: favorisLabel,
        evenementsLabel: evenementsLabel,
        messagesLabel: messagesLabel,
        mesSallesLabel: mesSallesLabel,
        profilLabel: profilLabel,
        onTabSelected: (onglet) {
          if (onglet == SallioTab.explorer) {
            return;
          }

          // Les autres onglets sont uniquement visuels.
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(messageIndisponible)));
        },
      ),
    );
  }
}
