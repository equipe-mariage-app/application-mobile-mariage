import 'package:flutter/material.dart';

/// Les destinations possibles dans Sallio.
enum SallioTab {
  explorer,
  carte,
  favoris,
  evenements,
  messages,
  mesSalles,
  profil,
}

/// Barre de navigation réutilisable de Sallio.
///
/// Par défaut, garde le fonctionnement de la feature #28.
/// Avec showAllTabs: true, affiche les cinq onglets
/// de la maquette Draw.io, dans une barre arrondie.
class SallioBottomNavigation extends StatelessWidget {
  final SallioTab selectedTab;
  final ValueChanged<SallioTab> onTabSelected;

  final bool isOwner;
  final bool showAllTabs;

  final String explorerLabel;
  final String mesSallesLabel;
  final String profilLabel;

  final String? favorisLabel;
  final String? evenementsLabel;
  final String? messagesLabel;

  // Conservé pour la compatibilité avec l'ancien code.
  final String? carteLabel;

  const SallioBottomNavigation({
    super.key,
    required this.selectedTab,
    required this.onTabSelected,
    required this.explorerLabel,
    required this.mesSallesLabel,
    required this.profilLabel,
    this.favorisLabel,
    this.evenementsLabel,
    this.messagesLabel,
    this.carteLabel,
    this.isOwner = false,
    this.showAllTabs = false,
  }) : assert(
         !showAllTabs ||
             (favorisLabel != null &&
                 messagesLabel != null &&
                 (evenementsLabel != null || carteLabel != null)),
         'Les libellés Favoris, Événements et Messages '
         'sont obligatoires lorsque showAllTabs est activé.',
       );

  @override
  Widget build(BuildContext context) {
    final tabs = showAllTabs
        ? <SallioTab>[
            SallioTab.explorer,
            SallioTab.favoris,
            SallioTab.evenements,
            SallioTab.messages,
            SallioTab.profil,
          ]
        : <SallioTab>[
            SallioTab.explorer,
            if (isOwner) SallioTab.mesSalles,
            SallioTab.profil,
          ];

    final index = tabs.indexOf(selectedTab);

    final navigation = NavigationBar(
      height: showAllTabs ? 72 : 80,
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      selectedIndex: index < 0 ? 0 : index,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      onDestinationSelected: (newIndex) {
        onTabSelected(tabs[newIndex]);
      },
      destinations: [
        NavigationDestination(
          icon: const Icon(Icons.search_outlined),
          selectedIcon: const Icon(Icons.search),
          label: explorerLabel,
        ),

        if (showAllTabs) ...[
          NavigationDestination(
            icon: const Icon(Icons.favorite_border),
            selectedIcon: const Icon(Icons.favorite),
            label: favorisLabel!,
          ),

          NavigationDestination(
            icon: const Icon(Icons.calendar_today_outlined),
            selectedIcon: const Icon(Icons.calendar_today),
            label: evenementsLabel ?? carteLabel!,
          ),

          NavigationDestination(
            icon: const Icon(Icons.mail_outline),
            selectedIcon: const Icon(Icons.mail),
            label: messagesLabel!,
          ),
        ],

        if (!showAllTabs && isOwner)
          NavigationDestination(
            icon: const Icon(Icons.business_outlined),
            selectedIcon: const Icon(Icons.business),
            label: mesSallesLabel,
          ),

        NavigationDestination(
          icon: const Icon(Icons.sentiment_satisfied_outlined),
          selectedIcon: const Icon(Icons.sentiment_satisfied),
          label: profilLabel,
        ),
      ],
    );

    // Ancien affichage conservé pour les écrans de la #28.
    if (!showAllTabs) {
      return navigation;
    }

    // Affichage arrondi de la maquette Draw.io.
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: NavigationBarTheme(
              data: NavigationBarThemeData(
                labelTextStyle: WidgetStateProperty.all(
                  const TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
                ),
                iconTheme: WidgetStateProperty.all(
                  const IconThemeData(size: 22),
                ),
              ),
              child: navigation,
            ),
          ),
        ),
      ),
    );
  }
}
