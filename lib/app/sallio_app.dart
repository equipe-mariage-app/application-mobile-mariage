import 'package:flutter/material.dart';

import '../core/theme/sallio_theme.dart';
import '../core/widgets/sallio_bottom_navigation.dart';
import '../core/widgets/sallio_primary_button.dart';
import '../features/catalogue/presentation/catalogue_page.dart';
import '../features/mes_salles/presentation/mes_salles_page.dart';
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

          _ProfilProvisoirePage(
            onMesSalles: _ouvrirMesSalles,
            onHistorique: _ouvrirHistorique,
          ),

          // Vue provisoire de l'onglet Événements.
          // Elle réutilise le même historique de #47.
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

class _ProfilProvisoirePage extends StatelessWidget {
  const _ProfilProvisoirePage({
    required this.onMesSalles,
    required this.onHistorique,
  });

  final VoidCallback onMesSalles;
  final VoidCallback onHistorique;

  @override
  Widget build(BuildContext context) {
    final textes = AppLocalizations.of(context);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 20),

          const Icon(
            Icons.account_circle_outlined,
            size: 72,
            color: SallioColors.primary,
          ),

          const SizedBox(height: 16),

          Text(
            textes.navProfile,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium,
          ),

          const SizedBox(height: 28),

          // Entrée demandée par #47 et #57.
          Card(
            child: ListTile(
              leading: const Icon(
                Icons.history_outlined,
                color: SallioColors.primary,
              ),
              title: Text(textes.reservationHistoryTitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: onHistorique,
            ),
          ),

          const SizedBox(height: 16),

          // Espace propriétaire déjà réalisé dans #46.
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    textes.ownerProfileAccess,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),

                  const SizedBox(height: 10),

                  Text(textes.ownerProfileIntro),

                  const SizedBox(height: 18),

                  SallioPrimaryButton(
                    label: textes.ownerMyVenues,
                    onPressed: onMesSalles,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          Text(
            textes.ownerDemoNotice,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
