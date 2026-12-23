import 'package:flutter/material.dart';

import 'core/theme/sallio_theme.dart';
import 'core/widgets/sallio_bottom_navigation.dart';
import 'core/widgets/sallio_state_views.dart';
import 'core/widgets/sallio_venue_card.dart';

void main() {
  runApp(const SallioPreviewApp());
}

// Application temporaire pour tester les composants Sallio.
class SallioPreviewApp extends StatelessWidget {
  const SallioPreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sallio',
      debugShowCheckedModeBanner: false,
      theme: SallioTheme.light,
      home: const SallioPreviewScreen(),
    );
  }
}

// Écran de démonstration interactif.
class SallioPreviewScreen extends StatefulWidget {
  const SallioPreviewScreen({super.key});

  @override
  State<SallioPreviewScreen> createState() => _SallioPreviewScreenState();
}

class _SallioPreviewScreenState extends State<SallioPreviewScreen> {
  // Onglet sélectionné dans la navigation basse.
  SallioTab _selectedTab = SallioTab.explorer;

  // État simulé du catalogue.
  String _demoState = 'catalogue';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sallio'),

        // Menu pour tester les différents états.
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Tester les états',
            onSelected: (value) {
              setState(() {
                _selectedTab = SallioTab.explorer;
                _demoState = value;
              });
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'catalogue', child: Text('Catalogue')),
              PopupMenuItem(value: 'chargement', child: Text('Chargement')),
              PopupMenuItem(value: 'vide', child: Text('Liste vide')),
              PopupMenuItem(value: 'erreur', child: Text('Erreur')),
            ],
          ),
        ],
      ),

      // Contenu de l'onglet sélectionné.
      body: SafeArea(child: _buildCurrentPage()),

      // Navigation historique de la feature #28.
      bottomNavigationBar: SallioBottomNavigation(
        explorerLabel: 'Explorer',
        mesSallesLabel: 'Mes salles',
        profilLabel: 'Profil',
        selectedTab: _selectedTab,

        // Rôle propriétaire simulé pour la démonstration.
        isOwner: true,

        onTabSelected: (tab) {
          setState(() {
            _selectedTab = tab;
          });
        },
      ),
    );
  }

  // Construit l'écran selon l'onglet et l'état.
  Widget _buildCurrentPage() {
    // Ces états ne concernent que l'onglet Explorer.
    if (_selectedTab == SallioTab.explorer) {
      switch (_demoState) {
        case 'chargement':
          return const SallioLoadingView(message: 'Chargement des salles...');

        case 'vide':
          return const SallioEmptyView(
            title: 'Aucune salle trouvée',
            message: 'Modifie tes critères de recherche.',
          );

        case 'erreur':
          return SallioErrorView(
            message: 'Impossible de charger les salles.',
            retryLabel: 'Réessayer',
            onRetry: () {
              setState(() {
                _demoState = 'catalogue';
              });

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Nouvelle tentative simulée')),
              );
            },
          );

        case 'catalogue':
          break;

        default:
          break;
      }
    }

    // Écrans de la navigation.
    switch (_selectedTab) {
      case SallioTab.explorer:
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Trouve la salle idéale !',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            const Text(
              'Découvre les salles pour tes '
              'événements en Belgique.',
            ),
            const SizedBox(height: 16),

            // Composant de carte réutilisable.
            SallioVenueCard(
              name: 'Salle Royale',
              city: 'Liège',
              pricePerDay: 450,
              capacity: 150,
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Salle sélectionnée')),
                );
              },
            ),
          ],
        );

      case SallioTab.mesSalles:
        return const Center(
          child: Text(
            'Mes salles - Espace propriétaire',
            textAlign: TextAlign.center,
          ),
        );

      case SallioTab.carte:
        return const Center(
          child: Text('Carte - Écran à venir', textAlign: TextAlign.center),
        );

      case SallioTab.favoris:
        return const Center(
          child: Text('Favoris - Écran à venir', textAlign: TextAlign.center),
        );

      case SallioTab.evenements:
        return const Center(
          child: Text(
            'Événements - Écran à venir',
            textAlign: TextAlign.center,
          ),
        );

      case SallioTab.messages:
        return const Center(
          child: Text('Messages - Écran à venir', textAlign: TextAlign.center),
        );

      case SallioTab.profil:
        return const Center(
          child: Text('Mon profil Sallio', textAlign: TextAlign.center),
        );
    }
  }
}
