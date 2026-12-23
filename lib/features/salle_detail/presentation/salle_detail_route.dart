
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../catalogue/domain/salle.dart';
import '../../catalogue/presentation/catalogue_providers.dart';
import '../../reservation/domain/jour_reservation.dart';
import '../data/faux_disponibilites_repository.dart';
import '../domain/disponibilites_publiques_repository.dart';
import 'salle_detail_page.dart';

final salleDetailProvider =
    FutureProvider.family<Salle?, String>((ref, salleId) {
  return ref
      .watch(catalogueRepositoryProvider)
      .trouverSallePubliee(salleId);
});

/// Source provisoire remplaçable lorsque #40 sera disponible.
final disponibilitesPubliquesRepositoryProvider =
    Provider<DisponibilitesPubliquesRepository>(
  (ref) => FauxDisponibilitesRepository(),
);

final joursDeclaresProvider =
    FutureProvider.family<List<JourReservation>, String>(
  (ref, salleId) {
    return ref
        .watch(disponibilitesPubliquesRepositoryProvider)
        .listerJoursDeclares(salleId);
  },
);

class SalleDetailRoute extends ConsumerWidget {
  const SalleDetailRoute({
    super.key,
    required this.salleId,
    required this.onReserver,
  });

  final String salleId;
  final ValueChanged<Salle> onReserver;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textes = AppLocalizations.of(context);
    final resultat = ref.watch(salleDetailProvider(salleId));

    Widget chargement() {
      return Scaffold(
        appBar: AppBar(title: Text(textes.detailTitle)),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    Widget erreur(VoidCallback reessayer) {
      return Scaffold(
        appBar: AppBar(title: Text(textes.detailTitle)),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(textes.detailLoadError),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: reessayer,
                icon: const Icon(Icons.refresh),
                label: Text(textes.detailRetry),
              ),
            ],
          ),
        ),
      );
    }

    return resultat.when(
      loading: chargement,
      error: (error, stackTrace) => erreur(
        () => ref.invalidate(salleDetailProvider(salleId)),
      ),
      data: (salle) {
        if (salle == null) {
          return Scaffold(
            appBar: AppBar(
              title: Text(textes.detailTitle),
            ),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  textes.detailNotFound,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }

        final jours = ref.watch(joursDeclaresProvider(salleId));

        return jours.when(
          loading: chargement,
          error: (error, stackTrace) => erreur(
            () => ref.invalidate(joursDeclaresProvider(salleId)),
          ),
          data: (datesDeclarees) => SalleDetailPage(
            salle: salle,
            joursDeclares: datesDeclarees,
            onReserver: onReserver,
          ),
        );
      },
    );
  }
}
