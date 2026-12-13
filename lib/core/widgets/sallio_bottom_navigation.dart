import 'package:flutter/material.dart';

/// Les différentes destinations de Sallio.
enum SallioTab { explorer, mesSalles, profil }

/// Barre de navigation réutilisable.
class SallioBottomNavigation extends StatelessWidget {
  final SallioTab selectedTab;
  final ValueChanged<SallioTab> onTabSelected;
  final bool isOwner;

  const SallioBottomNavigation({
    super.key,
    required this.selectedTab,
    required this.onTabSelected,
    this.isOwner = false,
  });

  @override
  Widget build(BuildContext context) {
    // Liste des onglets accessibles à l'utilisateur.
    final tabs = [
      SallioTab.explorer,
      if (isOwner) SallioTab.mesSalles,
      SallioTab.profil,
    ];

    final index = tabs.indexOf(selectedTab);

    return NavigationBar(
      selectedIndex: index < 0 ? 0 : index,

      // Informe l'écran parent du changement d'onglet.
      onDestinationSelected: (newIndex) {
        onTabSelected(tabs[newIndex]);
      },

      destinations: [
        const NavigationDestination(
          icon: Icon(Icons.search_outlined),
          selectedIcon: Icon(Icons.search),
          label: 'Explorer',
        ),

        if (isOwner)
          const NavigationDestination(
            icon: Icon(Icons.business_outlined),
            selectedIcon: Icon(Icons.business),
            label: 'Mes salles',
          ),

        const NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: 'Profil',
        ),
      ],
    );
  }
}
