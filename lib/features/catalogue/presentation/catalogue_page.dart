import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/sallio_theme.dart';
import '../../../core/widgets/sallio_venue_card.dart';
import '../../../core/widgets/sallio_state_views.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/filtrer_salles.dart';
import '../domain/salle.dart';
import 'catalogue_view_model.dart';

// Catégories provisoires des salles de démonstration.
// Elles seront remplacées par les vraies catégories.
const _typesParSalleDemo = <String, Set<TypeEvenement>>{
  'salle-demo-1': {TypeEvenement.mariage, TypeEvenement.anniversaire},
  'salle-demo-2': {TypeEvenement.anniversaire, TypeEvenement.seminaire},
  'salle-demo-3': {TypeEvenement.anniversaire, TypeEvenement.seminaire},
  'salle-demo-4': {TypeEvenement.mariage, TypeEvenement.seminaire},
};

// Villes présentes sur la maquette Draw.io.
const _villesPhares = <String>['Liège', 'Bruxelles', 'Namur', 'Anvers'];

class CataloguePage extends ConsumerStatefulWidget {
  const CataloguePage({super.key});

  @override
  ConsumerState<CataloguePage> createState() => _CataloguePageState();
}

class _CataloguePageState extends ConsumerState<CataloguePage> {
  String _recherche = '';
  TypeEvenement? _typeSelectionne;
  String? _villeSelectionnee;

  // ---------------------------------
  // CATEGORIES D'EVENEMENTS
  // ---------------------------------

  Widget _boutonFiltre(String titre, TypeEvenement? type) {
    final estSelectionne = _typeSelectionne == type;

    return ChoiceChip(
      label: Text(titre),
      selected: estSelectionne,
      showCheckmark: false,
      selectedColor: SallioColors.primary,
      backgroundColor: Colors.white,
      side: BorderSide(
        color: estSelectionne ? SallioColors.primary : const Color(0xFFE5E7EB),
      ),
      shape: const StadiumBorder(),
      labelStyle: TextStyle(
        color: estSelectionne ? Colors.white : SallioColors.primary,
        fontWeight: estSelectionne ? FontWeight.bold : FontWeight.normal,
        fontSize: 12,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      onSelected: (_) {
        setState(() {
          _typeSelectionne = type;
        });
      },
    );
  }

  // ---------------------------------
  // ICONES DES VILLES
  // ---------------------------------

  IconData _iconeVille(String ville) {
    switch (ville.toLowerCase()) {
      case 'liège':
        return Icons.account_balance;
      case 'bruxelles':
        return Icons.location_city;
      case 'namur':
        return Icons.castle_outlined;
      case 'anvers':
        return Icons.anchor;
      default:
        return Icons.location_city;
    }
  }

  // ---------------------------------
  // TUILES DES VILLES PHARES
  // ---------------------------------

  Widget _tuileVille(String ville, bool estSelectionnee) {
    final estOrange = ville == 'Bruxelles' || ville == 'Anvers';

    // Orange de la maquette, avec une sélection
    // visuellement identifiable.
    final couleur = estOrange ? const Color(0xFFB84A00) : SallioColors.primary;

    return Semantics(
      button: true,
      selected: estSelectionnee,
      label: 'Filtrer les salles à $ville',
      child: Material(
        color: couleur,
        borderRadius: BorderRadius.circular(13),
        child: InkWell(
          borderRadius: BorderRadius.circular(13),
          onTap: () {
            setState(() {
              _villeSelectionnee = estSelectionnee ? null : ville;
            });
          },
          child: Container(
            constraints: const BoxConstraints(minHeight: 76),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              border: estSelectionnee
                  ? Border.all(color: SallioColors.primary, width: 3)
                  : null,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(_iconeVille(ville), color: Colors.white, size: 25),
                const SizedBox(height: 5),
                Text(
                  ville,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------
  // EN-TETE ACCUEIL / EXPLORER
  // ---------------------------------

  Widget _construireEntete(List<String> villes, String? villeActive) {
    final facteurTexte = MediaQuery.textScalerOf(context).scale(14) / 14;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. RECHERCHE ARRONDIE
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 20, 8, 8),
          child: Material(
            color: Colors.white,
            elevation: 3,
            shadowColor: Colors.black26,
            borderRadius: BorderRadius.circular(32),
            child: TextField(
              decoration: InputDecoration(
                hintText: ' Rechercher une salle en Belgique...',
                hintStyle: const TextStyle(
                  color: Color(0xFF6B7280),
                  fontSize: 13,
                ),
                prefixIcon: const Icon(
                  Icons.search,
                  size: 19,
                  color: SallioColors.primary,
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 17,
                  horizontal: 14,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(32),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(32),
                  borderSide: const BorderSide(
                    color: SallioColors.primary,
                    width: 1.5,
                  ),
                ),
              ),
              onChanged: (valeur) {
                setState(() {
                  _recherche = valeur;
                });
              },
            ),
          ),
        ),

        // 2. CATEGORIES COMME SUR DRAW.IO
        const SizedBox(height: 5),

        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              _boutonFiltre('Tout', null),
              const SizedBox(width: 7),
              _boutonFiltre('Mariages', TypeEvenement.mariage),
              const SizedBox(width: 7),
              _boutonFiltre('Anniversaires', TypeEvenement.anniversaire),
              const SizedBox(width: 7),
              _boutonFiltre("Soirées d'entreprise", TypeEvenement.seminaire),
            ],
          ),
        ),

        // 3. VILLES PHARES
        const SizedBox(height: 12),

        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            'Villes phares',
            style: TextStyle(
              color: SallioColors.primary,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        const SizedBox(height: 9),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Quatre tuiles sur téléphone.
              // À 200 % de texte, on passe
              // sur deux lignes pour éviter
              // de masquer les libellés.
              final deuxLignes = contraintesPetites(
                constraints.maxWidth,
                facteurTexte,
              );

              if (deuxLignes) {
                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _tuileVille(
                            _villesPhares[0],
                            _villesPhares[0] == villeActive,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _tuileVille(
                            _villesPhares[1],
                            _villesPhares[1] == villeActive,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _tuileVille(
                            _villesPhares[2],
                            _villesPhares[2] == villeActive,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _tuileVille(
                            _villesPhares[3],
                            _villesPhares[3] == villeActive,
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              }

              return Row(
                children: [
                  for (var i = 0; i < _villesPhares.length; i++) ...[
                    if (i > 0) const SizedBox(width: 7),
                    Expanded(
                      child: _tuileVille(
                        _villesPhares[i],
                        _villesPhares[i] == villeActive,
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ),

        // 4. FILTRE PAR VILLE
        //
        // Conservé pour ne pas perdre
        // le filtre complémentaire existant.
        const SizedBox(height: 12),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: DropdownButtonFormField<String>(
            key: ValueKey(villeActive),
            initialValue: villeActive ?? '',
            isExpanded: true,
            decoration: InputDecoration(
              labelText: 'Ville',
              prefixIcon: const Icon(Icons.location_on_outlined),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            items: [
              const DropdownMenuItem<String>(
                value: '',
                child: Text('Toutes les villes'),
              ),
              for (final ville in {...villes, ..._villesPhares})
                DropdownMenuItem<String>(value: ville, child: Text(ville)),
            ],
            onChanged: (valeur) {
              setState(() {
                _villeSelectionnee = valeur == null || valeur.isEmpty
                    ? null
                    : valeur;
              });
            },
          ),
        ),

        // 5. SALLES POPULAIRES
        const SizedBox(height: 17),

        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            'Salles populaires',
            style: TextStyle(
              color: SallioColors.primary,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        const SizedBox(height: 12),
      ],
    );
  }

  bool contraintesPetites(double largeur, double facteurTexte) {
    return largeur < 310 || facteurTexte >= 1.5;
  }

  // ---------------------------------
  // COMPOSANTS D'ETAT DE LA #28
  // ---------------------------------

  Widget _etatDansListe(Widget enfant) {
    return SliverToBoxAdapter(child: SizedBox(height: 300, child: enfant));
  }

  // ---------------------------------
  // CARTE DE SALLE COMMUNE #28
  // ---------------------------------

  Widget _carteSalle(
    Salle salle,
    AppLocalizations textes, {
    required bool compact,
  }) {
    return SallioVenueCard(
      key: ValueKey(salle.id),
      name: salle.nom,
      city: salle.ville,
      pricePerDay: salle.prixJournalierEnCentimes / 100,
      capacity: salle.capacite,
      priceLabel: textes.cataloguePrixParJour(
        salle.prixJournalierEnCentimes / 100,
      ),
      capacityLabel: '${salle.capacite} personnes',
      unavailableImageLabel: 'Photo indisponible',
      imageSemanticLabel: salle.nom,
      compact: compact,
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Salle sélectionnée : ${salle.nom}')),
        );
      },
    );
  }

  // ---------------------------------
  // PAGE DU CATALOGUE
  // ---------------------------------

  @override
  Widget build(BuildContext context) {
    final catalogue = ref.watch(catalogueViewModelProvider);

    final textes = AppLocalizations.of(context);

    final villes = catalogue.maybeWhen(
      data: (salles) {
        final liste = salles
            .map((salle) => salle.ville.trim())
            .where((ville) => ville.isNotEmpty)
            .toSet()
            .toList();

        liste.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

        return liste;
      },
      orElse: () => <String>[],
    );

    // Permet de sélectionner Anvers
    // même sans salle de démonstration.
    final villesDisponibles = <String>{...villes, ..._villesPhares};

    final villeActive = villesDisponibles.contains(_villeSelectionnee)
        ? _villeSelectionnee
        : null;

    return Scaffold(
      backgroundColor: Colors.white,

      // Aucun AppBar bleu :
      // conforme à la maquette Accueil.
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _construireEntete(villes, villeActive)),

            catalogue.when<Widget>(
              skipLoadingOnRefresh: false,

              loading: () => _etatDansListe(
                SallioLoadingView(message: textes.catalogueLoading),
              ),

              error: (error, stackTrace) => _etatDansListe(
                SallioErrorView(
                  message: textes.catalogueLoadError,
                  retryLabel: 'Réessayer',
                  onRetry: () {
                    ref.read(catalogueViewModelProvider.notifier).reessayer();
                  },
                ),
              ),

              data: (salles) {
                if (salles.isEmpty) {
                  return _etatDansListe(
                    SallioEmptyView(
                      title: textes.catalogueEmpty,
                      message: 'Aucune salle disponible pour le moment.',
                    ),
                  );
                }

                final resultats = filtrerSalles(
                  salles: salles,
                  recherche: _recherche,
                  typesParSalle: _typesParSalleDemo,
                  typeEvenement: _typeSelectionne,
                  ville: villeActive,
                );

                if (resultats.isEmpty) {
                  return _etatDansListe(
                    const SallioEmptyView(
                      title: 'Aucune salle trouvée',
                      message:
                          'Essaie une autre recherche ou modifie les filtres.',
                    ),
                  );
                }

                return SliverLayoutBuilder(
                  builder: (context, constraints) {
                    final largeur = constraints.crossAxisExtent;

                    final facteurTexte =
                        MediaQuery.textScalerOf(context).scale(14) / 14;

                    final uneColonne = largeur < 350 || facteurTexte >= 1.5;

                    if (uneColonne) {
                      return SliverPadding(
                        padding: const EdgeInsets.fromLTRB(8, 0, 8, 24),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate((
                            context,
                            index,
                          ) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _carteSalle(
                                resultats[index],
                                textes,
                                compact: false,
                              ),
                            );
                          }, childCount: resultats.length),
                        ),
                      );
                    }

                    final colonnes = largeur >= 900
                        ? 4
                        : largeur >= 600
                        ? 3
                        : 2;

                    return SliverPadding(
                      padding: const EdgeInsets.fromLTRB(8, 0, 8, 24),
                      sliver: SliverGrid(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: colonnes,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 10,
                          mainAxisExtent:
                              (largeur - 16 - ((colonnes - 1) * 10)) /
                                  colonnes +
                              (facteurTexte >= 1.2 ? 175 : 145),
                        ),
                        delegate: SliverChildBuilderDelegate((context, index) {
                          return _carteSalle(
                            resultats[index],
                            textes,
                            compact: true,
                          );
                        }, childCount: resultats.length),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
