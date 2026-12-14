import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/generated/app_localizations.dart';
import 'catalogue_view_model.dart';

class CataloguePage extends ConsumerWidget {
  const CataloguePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final salles = ref.watch(catalogueViewModelProvider);
    final textes = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(textes.catalogueTitle)),
      body: salles.when(
        skipLoadingOnRefresh: false,
        loading: () => Center(
          child: CircularProgressIndicator(
            semanticsLabel: textes.catalogueLoading,
          ),
        ),
        error: (error, stackTrace) => Center(
          child: TextButton(
            onPressed: () =>
                ref.read(catalogueViewModelProvider.notifier).reessayer(),
            child: Text(textes.catalogueLoadError),
          ),
        ),
        data: (salles) {
          if (salles.isEmpty) {
            return Center(child: Text(textes.catalogueEmpty));
          }

          return ListView.builder(
            itemCount: salles.length,
            itemBuilder: (context, index) {
              final salle = salles[index];
              return ListTile(
                title: Text(salle.nom),
                isThreeLine: true,
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(salle.ville),
                    Text(
                      textes.cataloguePrixParJour(
                        salle.prixJournalierEnCentimes / 100,
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
