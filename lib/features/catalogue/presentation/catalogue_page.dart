import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'catalogue_view_model.dart';

class CataloguePage extends ConsumerWidget {
  const CataloguePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final salles = ref.watch(catalogueViewModelProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Catalogue Sallio')),
      body: salles.when(
        skipLoadingOnRefresh: false,
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: TextButton(
            onPressed: () =>
                ref.read(catalogueViewModelProvider.notifier).reessayer(),
            child: const Text('Impossible de charger le catalogue. Réessayer'),
          ),
        ),
        data: (salles) {
          if (salles.isEmpty) {
            return const Center(child: Text('Aucune salle publiée'));
          }

          return ListView.builder(
            itemCount: salles.length,
            itemBuilder: (context, index) {
              final salle = salles[index];
              return ListTile(
                title: Text(salle.nom),
                subtitle: Text(salle.ville),
              );
            },
          );
        },
      ),
    );
  }
}
