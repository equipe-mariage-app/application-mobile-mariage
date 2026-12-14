import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/sallio_theme.dart';
import '../../../core/widgets/sallio_text_field.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/filtrer_salles.dart';
import '../domain/salle.dart';
import 'catalogue_view_model.dart';

// Types d'événements fictifs pour les salles de démonstration.
// Ils seront remplacés par les vraies données du projet.
const _typesParSalleDemo = <String, Set<TypeEvenement>>{
  'salle-demo-1': {TypeEvenement.mariage, TypeEvenement.anniversaire},
  'salle-demo-2': {TypeEvenement.anniversaire, TypeEvenement.seminaire},
  'salle-demo-3': {TypeEvenement.anniversaire, TypeEvenement.seminaire},
  'salle-demo-4': {TypeEvenement.mariage, TypeEvenement.seminaire},
};

// Page du catalogue public de Sallio.
class CataloguePage extends ConsumerStatefulWidget {
  const CataloguePage({super.key});

  @override
  ConsumerState<CataloguePage> createState() => _CataloguePageState();
}

class _CataloguePageState extends ConsumerState<CataloguePage> {
  // Texte écrit dans le champ de recherche.
  String _recherche = '';

  // Type d'événement sélectionné.
  // null signifie "Tous".
  TypeEvenement? _typeSelectionne;

  // Ville sélectionnée.
  // null signifie "Toutes les villes".
  String? _villeSelectionnee;

  // Construit un bouton de filtre.
  Widget _boutonFiltre(String titre, TypeEvenement? type) {
    final estSelectionne = _typeSelectionne == type;

    return ChoiceChip(
      label: Text(titre),
      selected: estSelectionne,
      selectedColor: const Color(0xFFFFE6D5),
      labelStyle: TextStyle(
        color: SallioColors.primary,
        fontWeight: estSelectionne ? FontWeight.bold : FontWeight.normal,
      ),
      onSelected: (_) {
        setState(() {
          _typeSelectionne = type;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Récupère les salles avec Riverpod.
    final catalogue = ref.watch(catalogueViewModelProvider);

    // Récupère les traductions.
    final textes = AppLocalizations.of(context);

    // Liste automatiquement toutes les villes du catalogue.
    final villes = catalogue.maybeWhen(
      data: (salles) {
        final liste = salles
            .map((salle) => salle.ville.trim())
            .where((ville) => ville.isNotEmpty)
            .toSet()
            .toList();

        // Trie les villes par ordre alphabétique.
        liste.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

        return liste;
      },
      orElse: () => <String>[],
    );

    // Si une ville n'existe plus, on affiche "Toutes les villes".
    final villeActive = villes.contains(_villeSelectionnee)
        ? _villeSelectionnee
        : null;

    return Scaffold(
      appBar: AppBar(title: Text(textes.catalogueTitle)),

      body: SafeArea(
        child: Column(
          children: [
            // ----------------------------------
            // 1. BARRE DE RECHERCHE
            // ----------------------------------
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: SallioTextField(
                label: 'Rechercher une salle',
                hint: 'Nom, ville ou description',
                prefixIcon: Icons.search,
                onChanged: (valeur) {
                  setState(() {
                    _recherche = valeur;
                  });
                },
              ),
            ),

            // ----------------------------------
            // 2. FILTRE PAR VILLE
            // ----------------------------------
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: DropdownButtonFormField<String>(
                key: ValueKey(villeActive),
                initialValue: villeActive ?? '',
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: 'Ville',
                  prefixIcon: const Icon(Icons.location_on_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),

                // Génère les options à partir du catalogue.
                items: [
                  const DropdownMenuItem<String>(
                    value: '',
                    child: Text('Toutes les villes'),
                  ),

                  for (final ville in villes)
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

            // ----------------------------------
            // 3. FILTRES PAR TYPE D'ÉVÉNEMENT
            // ----------------------------------
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Type d'événement",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: SallioColors.primary,
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Wrap passe automatiquement à la ligne
                  // si les boutons prennent trop de place.
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      _boutonFiltre('Tous', null),

                      _boutonFiltre('Mariage', TypeEvenement.mariage),

                      _boutonFiltre('Anniversaire', TypeEvenement.anniversaire),

                      _boutonFiltre('Séminaire', TypeEvenement.seminaire),
                    ],
                  ),
                ],
              ),
            ),

            // ----------------------------------
            // 4. RÉSULTATS DU CATALOGUE
            // ----------------------------------
            Expanded(
              child: catalogue.when(
                skipLoadingOnRefresh: false,

                // Affichage pendant le chargement.
                loading: () => Center(
                  child: CircularProgressIndicator(
                    semanticsLabel: textes.catalogueLoading,
                  ),
                ),

                // Affichage en cas d'erreur.
                error: (error, stackTrace) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: TextButton(
                      onPressed: () {
                        ref
                            .read(catalogueViewModelProvider.notifier)
                            .reessayer();
                      },
                      child: Text(textes.catalogueLoadError),
                    ),
                  ),
                ),

                // Les données ont été récupérées.
                data: (salles) {
                  // Aucune salle publiée.
                  if (salles.isEmpty) {
                    return Center(child: Text(textes.catalogueEmpty));
                  }

                  // Combine :
                  // - la recherche par mot-clé ;
                  // - le type d'événement ;
                  // - la ville choisie.
                  final resultats = filtrerSalles(
                    salles: salles,
                    recherche: _recherche,
                    typesParSalle: _typesParSalleDemo,
                    typeEvenement: _typeSelectionne,
                    ville: villeActive,
                  );

                  // Aucun résultat après filtrage.
                  if (resultats.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.search_off,
                              size: 56,
                              color: SallioColors.primary,
                            ),

                            SizedBox(height: 16),

                            Text(
                              'Aucune salle trouvée',
                              textAlign: TextAlign.center,
                            ),

                            SizedBox(height: 8),

                            Text(
                              'Essaie une autre recherche '
                              'ou modifie les filtres.',
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  // Affiche les salles sous forme de cartes.
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),

                    children: [
                      for (final salle in resultats)
                        _CarteSalleCatalogue(
                          key: ValueKey(salle.id),
                          salle: salle,

                          // Le prix est stocké en centimes.
                          // On le convertit en euros et on
                          // utilise le format selon la langue.
                          prixLocalise: textes.cataloguePrixParJour(
                            salle.prixJournalierEnCentimes / 100,
                          ),

                          // La fiche détaillée sera ajoutée
                          // dans une autre issue.
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Salle sélectionnée : '
                                  '${salle.nom}',
                                ),
                              ),
                            );
                          },
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ----------------------------------
// CARTE VISUELLE D'UNE SALLE
// ----------------------------------
class _CarteSalleCatalogue extends StatelessWidget {
  final Salle salle;
  final String prixLocalise;
  final VoidCallback onTap;

  const _CarteSalleCatalogue({
    super.key,
    required this.salle,
    required this.prixLocalise,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 2,
      clipBehavior: Clip.antiAlias,

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),

      child: InkWell(
        onTap: onTap,

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Emplacement provisoire pour la photo.
            AspectRatio(
              aspectRatio: 16 / 9,

              child: Container(
                color: const Color(0xFFE9EDF2),
                alignment: Alignment.center,

                child: const Icon(
                  Icons.image_outlined,
                  size: 56,
                  color: SallioColors.primary,
                  semanticLabel: 'Photo indisponible',
                ),
              ),
            ),

            // Informations sur la salle.
            Padding(
              padding: const EdgeInsets.all(16),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nom de la salle.
                  Text(salle.nom, style: theme.textTheme.titleLarge),

                  const SizedBox(height: 12),

                  // Ville.
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        color: SallioColors.primary,
                      ),

                      const SizedBox(width: 8),

                      Expanded(child: Text(salle.ville)),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // Capacité.
                  Row(
                    children: [
                      const Icon(
                        Icons.people_outline,
                        color: SallioColors.primary,
                      ),

                      const SizedBox(width: 8),

                      Expanded(child: Text('${salle.capacite} personnes')),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Prix journalier.
                  Text(
                    prixLocalise,

                    style: theme.textTheme.titleMedium?.copyWith(
                      color: SallioColors.accent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
