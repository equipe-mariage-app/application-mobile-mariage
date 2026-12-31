import 'package:flutter/material.dart';

import '../core/theme/sallio_theme.dart';
import '../core/widgets/sallio_bottom_navigation.dart';
import '../features/catalogue/presentation/catalogue_page.dart';
import '../features/mes_salles/presentation/mes_salles_page.dart';
import '../features/profil/presentation/profil_page.dart';
import '../features/reservation/presentation/historique_reservations_page.dart';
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

class _SallioHome extends StatefulWidget {
  const _SallioHome();

  @override
  State<_SallioHome> createState() => _SallioHomeState();
}

class _SallioHomeState extends State<_SallioHome> {
  SallioTab _ongletActuel = SallioTab.explorer;

  void _ouvrirMesSalles() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const MesSallesPage()));
  }

  void _ouvrirHistorique() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const HistoriqueReservationsPage(),
      ),
    );
  }

  void _ouvrirContacts() {
    final textes = AppLocalizations.of(context);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(textes.screenUnavailable)));
  }

  void _ouvrirParametres() {
    // L'écran 10 du draw.io sera développé ensuite.
    final textes = AppLocalizations.of(context);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(textes.screenUnavailable)));
  }

  @override
  Widget build(BuildContext context) {
    final textes = AppLocalizations.of(context);

    final index = switch (_ongletActuel) {
      SallioTab.profil => 1,
      SallioTab.evenements => 2,
      _ => 0,
    };

    return Scaffold(
      body: IndexedStack(
        index: index,
        children: [
          const CataloguePage(),

          // Nouveau Profil de #57 : Marcin Tznadel.
          ProfilPage(
            onHistorique: _ouvrirHistorique,
            onContacts: _ouvrirContacts,
            onDevenirProprietaire: _ouvrirMesSalles,
            onParametres: _ouvrirParametres,
          ),

          // Accès provisoire à l'historique depuis
          // Événements, conservé depuis #47.
          const HistoriqueReservationsPage(),
        ],
      ),
      bottomNavigationBar: SallioBottomNavigation(
        selectedTab: _ongletActuel,
        showAllTabs: true,
        isOwner: false,
        explorerLabel: textes.navExplorer,
        favorisLabel: textes.navFavorites,
        evenementsLabel: textes.navEvents,
        messagesLabel: textes.navMessages,
        mesSallesLabel: textes.navMyVenues,
        profilLabel: textes.navProfile,
        onTabSelected: (onglet) {
          if (onglet == SallioTab.explorer ||
              onglet == SallioTab.profil ||
              onglet == SallioTab.evenements) {
            setState(() {
              _ongletActuel = onglet;
            });
            return;
          }

          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(textes.screenUnavailable)));
        },
      ),
    );
  }
}
