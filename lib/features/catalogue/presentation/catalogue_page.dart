import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../reservation/presentation/reservation_demarrage_page.dart';
import '../../salle_detail/presentation/salle_detail_route.dart';

import '../../../core/theme/sallio_theme.dart';
import '../../../core/widgets/sallio_state_views.dart';
import '../../../core/widgets/sallio_venue_card.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/filtrer_salles.dart';
import '../domain/salle.dart';
import 'catalogue_view_model.dart';

// Catégories provisoires des salles de démonstration.
const _typesParSalleDemo = <String, Set<TypeEvenement>>{
  'salle-demo-1': {TypeEvenement.mariage, TypeEvenement.anniversaire},
  'salle-demo-2': {TypeEvenement.anniversaire, TypeEvenement.seminaire},
  'salle-demo-3': {TypeEvenement.anniversaire, TypeEvenement.seminaire},
  'salle-demo-4': {TypeEvenement.mariage, TypeEvenement.seminaire},
};

// Villes présentes dans la maquette Draw.io.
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

  // Contrôleur permettant de vider le champ de recherche.
  final TextEditingController _rechercheController = TextEditingController();

  @override
  void dispose() {
    _rechercheController.dispose();
    super.dispose();
  }

  // CU-01 : réinitialisation de tous les filtres.
  void _reinitialiserFiltres() {
    _rechercheController.clear();

    setState(() {
      _recherche = '';
      _typeSelectionne = null;
      _villeSelectionnee = null;
    });
  }

  // -----------------------------------------
  // FILTRES PAR TYPE D'ÉVÉNEMENT
  // -----------------------------------------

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

  // -----------------------------------------
  // ICÔNES DES VILLES
  // -----------------------------------------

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

  // -----------------------------------------
  // VILLES PHARES
  // -----------------------------------------

  Widget _tuileVille(String ville, bool estSelectionnee) {
    final textes = AppLocalizations.of(context);

    final estOrange = ville == 'Bruxelles' || ville == 'Anvers';

    // Correction du contraste WCAG :
    // #B84A00 au lieu de #FF7900.
    final couleur = estOrange ? const Color(0xFFB84A00) : SallioColors.primary;

    return Semantics(
      button: true,
      selected: estSelectionnee,
      label: textes.catalogueCityFilter(ville),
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

  // -----------------------------------------
  // EN-TÊTE DU CATALOGUE
  // -----------------------------------------

  Widget _construireEntete(List<String> villes, String? villeActive) {
    final textes = AppLocalizations.of(context);

    final facteurTexte = MediaQuery.textScalerOf(context).scale(14) / 14;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // BARRE DE RECHERCHE
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 20, 8, 8),
          child: Material(
            color: Colors.white,
            elevation: 3,
            shadowColor: Colors.black26,
            borderRadius: BorderRadius.circular(32),
            child: TextField(
              controller: _rechercheController,
              decoration: InputDecoration(
                hintText: textes.catalogueSearchHint,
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

        // CATÉGORIES
        const SizedBox(height: 5),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              _boutonFiltre(textes.catalogueFilterAll, null),
              const SizedBox(width: 7),
              _boutonFiltre(
                textes.catalogueFilterWeddings,
                TypeEvenement.mariage,
              ),
              const SizedBox(width: 7),
              _boutonFiltre(
                textes.catalogueFilterBirthdays,
                TypeEvenement.anniversaire,
              ),
              const SizedBox(width: 7),
              _boutonFiltre(
                textes.catalogueFilterCorporate,
                TypeEvenement.seminaire,
              ),
            ],
          ),
        ),

        // TITRE DES VILLES PHARES
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            textes.catalogueFeaturedCities,
            style: const TextStyle(
              color: SallioColors.primary,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 9),

        // QUATRE VILLES PHARES
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final deuxLignes =
                  constraints.maxWidth < 310 || facteurTexte >= 1.5;

              // Deux lignes sur petit écran
              // ou lorsque le texte est très agrandi.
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

        // FILTRE COMPLÉMENTAIRE PAR VILLE
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: DropdownButtonFormField<String>(
            key: ValueKey(villeActive),
            initialValue: villeActive ?? '',
            isExpanded: true,
            decoration: InputDecoration(
              labelText: textes.catalogueCityLabel,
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
              DropdownMenuItem<String>(
                value: '',
                child: Text(textes.catalogueAllCities),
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

        // SALLES POPULAIRES
        const SizedBox(height: 17),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            textes.cataloguePopularVenues,
            style: const TextStyle(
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

  // -----------------------------------------
  // ÉTATS COMMUNS DE LA FEATURE #28
  // -----------------------------------------

  Widget _etatDansListe(Widget enfant) {
    return SliverToBoxAdapter(child: SizedBox(height: 300, child: enfant));
  }

  // -----------------------------------------
  // CARTES DES SALLES
  // -----------------------------------------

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
      capacityLabel: textes.cataloguePeople(salle.capacite),
      unavailableImageLabel: textes.cataloguePhotoUnavailable,
      imageSemanticLabel: salle.nom,
      compact: compact,

      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => SalleDetailRoute(
              salleId: salle.id,
              onReserver: (salleSelectionnee) {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        ReservationDemarragePage(salle: salleSelectionnee),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  // -----------------------------------------
  // CONSTRUCTION DE LA PAGE
  // -----------------------------------------

  @override
  Widget build(BuildContext context) {
    final catalogue = ref.watch(catalogueViewModelProvider);

    final textes = AppLocalizations.of(context);

    // Villes disponibles dans les données.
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

    // Anvers reste visible même sans salle démo.
    final villesDisponibles = <String>{...villes, ..._villesPhares};

    final villeActive = villesDisponibles.contains(_villeSelectionnee)
        ? _villeSelectionnee
        : null;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Recherche, catégories et villes.
            SliverToBoxAdapter(child: _construireEntete(villes, villeActive)),

            // Chargement, erreur ou résultats.
            catalogue.when<Widget>(
              skipLoadingOnRefresh: false,

              loading: () => _etatDansListe(
                SallioLoadingView(message: textes.catalogueLoading),
              ),

              error: (error, stackTrace) => _etatDansListe(
                SallioErrorView(
                  message: textes.catalogueLoadError,
                  retryLabel: textes.catalogueRetry,
                  onRetry: () {
                    ref.read(catalogueViewModelProvider.notifier).reessayer();
                  },
                ),
              ),

              data: (salles) {
                // Aucune salle publiée.
                if (salles.isEmpty) {
                  return _etatDansListe(
                    SallioEmptyView(
                      title: textes.catalogueEmpty,
                      message: textes.catalogueNoVenuesMessage,
                    ),
                  );
                }

                // Recherche + type d'événement + ville.
                final resultats = filtrerSalles(
                  salles: salles,
                  recherche: _recherche,
                  typesParSalle: _typesParSalleDemo,
                  typeEvenement: _typeSelectionne,
                  ville: villeActive,
                );

                // ---------------------------------
                // CU-01 : AUCUN RÉSULTAT
                // ---------------------------------
                //
                // Affiche le message d'état vide
                // et le bouton de réinitialisation.
                if (resultats.isEmpty) {
                  return _etatDansListe(
                    Column(
                      children: [
                        Expanded(
                          child: SallioEmptyView(
                            title: textes.catalogueNoResultsTitle,
                            message: textes.catalogueNoResultsMessage,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          child: FilledButton.icon(
                            onPressed: _reinitialiserFiltres,
                            icon: const Icon(Icons.refresh),
                            label: Text(textes.catalogueResetFilters),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                // ---------------------------------
                // GRILLE RESPONSIVE DES SALLES
                // ---------------------------------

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
