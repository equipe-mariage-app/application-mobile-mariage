import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../catalogue/domain/salle.dart';
import '../../catalogue/presentation/catalogue_providers.dart';
import 'salle_detail_page.dart';

/// Charge une salle publique par son identifiant.
/// Le repository pourra être connecté à l'API plus tard.
final salleDetailProvider = FutureProvider.family<Salle?, String>((
  ref,
  salleId,
) {
  return ref.watch(catalogueRepositoryProvider).trouverSallePubliee(salleId);
});

/// Point d'entrée public de la fiche de salle.
/// Aucune connexion utilisateur n'est requise.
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

    return resultat.when(
      loading: () => Scaffold(
        appBar: AppBar(title: Text(textes.detailTitle)),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (erreur, stackTrace) => Scaffold(
        appBar: AppBar(title: Text(textes.detailTitle)),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(textes.detailLoadError),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () {
                  ref.invalidate(salleDetailProvider(salleId));
                },
                icon: const Icon(Icons.refresh),
                label: Text(textes.detailRetry),
              ),
            ],
          ),
        ),
      ),
      data: (salle) {
        if (salle == null) {
          return Scaffold(
            appBar: AppBar(title: Text(textes.detailTitle)),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(textes.detailNotFound, textAlign: TextAlign.center),
              ),
            ),
          );
        }

        return SalleDetailPage(salle: salle, onReserver: onReserver);
      },
    );
  }
}
