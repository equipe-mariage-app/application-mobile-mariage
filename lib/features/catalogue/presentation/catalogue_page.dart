import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/sallio_theme.dart';
import '../../../core/widgets/sallio_text_field.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/recherche_salles.dart';
import '../domain/salle.dart';
import 'catalogue_view_model.dart';

// Écran public du catalogue Sallio.
class CataloguePage extends ConsumerStatefulWidget {
  const CataloguePage({super.key});

  @override
  ConsumerState<CataloguePage> createState() => _CataloguePageState();
}

class _CataloguePageState extends ConsumerState<CataloguePage> {
  // Texte saisi dans la barre de recherche.
  String _recherche = '';

  @override
  Widget build(BuildContext context) {
    // Récupère les salles avec Riverpod.
    final catalogue = ref.watch(catalogueViewModelProvider);

    // Traductions de l'application.
    final textes = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(textes.catalogueTitle)),

      body: SafeArea(
        child: Column(
          children: [
            // Zone de recherche.
            Padding(
              padding: const EdgeInsets.all(16),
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

            // Zone des résultats.
            Expanded(
              child: catalogue.when(
                skipLoadingOnRefresh: false,

                // Chargement des salles.
                loading: () => Center(
                  child: CircularProgressIndicator(
                    semanticsLabel: textes.catalogueLoading,
                  ),
                ),

                // Erreur de chargement.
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

                // Données chargées avec succès.
                data: (salles) {
                  // Aucune salle publiée.
                  if (salles.isEmpty) {
                    return Center(child: Text(textes.catalogueEmpty));
                  }

                  // Recherche par nom, ville ou description.
                  final resultats = rechercherSalles(salles, _recherche);

                  // Aucune salle ne correspond à la recherche.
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
                              'Essaie un autre mot-clé.',
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  // Affichage des salles sous forme de cartes.
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    children: [
                      for (final salle in resultats)
                        _CarteSalleCatalogue(
                          key: ValueKey(salle.id),
                          salle: salle,

                          // Prix traduit et formaté.
                          prixLocalise: textes.cataloguePrixParJour(
                            salle.prixJournalierEnCentimes / 100,
                          ),

                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Salle sélectionnée : ${salle.nom}',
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

// Carte visuelle d'une salle dans le catalogue.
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
            // Emplacement de la future photo.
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
