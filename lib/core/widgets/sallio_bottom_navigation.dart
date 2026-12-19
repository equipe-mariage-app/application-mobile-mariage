import 'package:flutter/material.dart';

/// Les différentes destinations de Sallio.
enum SallioTab { explorer, mesSalles, profil }

/// Barre de navigation réutilisable de Sallio.
class SallioBottomNavigation extends StatelessWidget {
  final SallioTab selectedTab;
  final ValueChanged<SallioTab> onTabSelected;
  final bool isOwner;

  // Libellés traduits fournis par l'écran parent.
  final String explorerLabel;
  final String mesSallesLabel;
  final String profilLabel;

  const SallioBottomNavigation({
    super.key,
    required this.selectedTab,
    required this.onTabSelected,
    required this.explorerLabel,
    required this.mesSallesLabel,
    required this.profilLabel,
    this.isOwner = false,
  });

  @override
  Widget build(BuildContext context) {
    // Onglets disponibles selon le rôle de l'utilisateur.
    final tabs = [
      SallioTab.explorer,
      if (isOwner) SallioTab.mesSalles,
      SallioTab.profil,
    ];

    final index = tabs.indexOf(selectedTab);

    return NavigationBar(
      // Sélectionne Explorer si l'onglet demandé
      // n'est pas disponible pour cet utilisateur.
      selectedIndex: index < 0 ? 0 : index,

      // Informe l'écran parent lorsqu'un onglet est choisi.
      onDestinationSelected: (newIndex) {
        onTabSelected(tabs[newIndex]);
      },

      destinations: [
        NavigationDestination(
          icon: const Icon(Icons.search_outlined),
          selectedIcon: const Icon(Icons.search),
          label: explorerLabel,
        ),

        if (isOwner)
          NavigationDestination(
            icon: const Icon(Icons.business_outlined),
            selectedIcon: const Icon(Icons.business),
            label: mesSallesLabel,
          ),

        NavigationDestination(
          icon: const Icon(Icons.person_outline),
          selectedIcon: const Icon(Icons.person),
          label: profilLabel,
        ),
      ],
    );
  }
}
