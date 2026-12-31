import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/sallio_theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'profil_providers.dart';

class ProfilPublicPage extends ConsumerWidget {
  const ProfilPublicPage({super.key, required this.onRetour});

  final VoidCallback onRetour;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textes = AppLocalizations.of(context);
    final profilAsync = ref.watch(profilUtilisateurProvider);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Row(
            children: [
              IconButton(
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                icon: const Icon(Icons.arrow_back, color: SallioColors.primary),
                onPressed: onRetour,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  textes.profilePublicTitle,
                  style: const TextStyle(
                    color: SallioColors.primary,
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),

          profilAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (erreur, stackTrace) => Center(
              child: Column(
                children: [
                  Text(textes.reservationErrorGeneric),
                  TextButton(
                    onPressed: () {
                      ref.invalidate(profilUtilisateurProvider);
                    },
                    child: Text(textes.ownerRetry),
                  ),
                ],
              ),
            ),
            data: (profil) => Card(
              color: SallioColors.surface,
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 42,
                      backgroundColor: SallioColors.primary,
                      child: Text(
                        profil.initiale,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      profil.nomComplet,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 10),
                    Chip(
                      label: Text(
                        profil.estProprietaire
                            ? textes.profileOwnerRole
                            : textes.profileClientRole,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      textes.profilePublicIntro,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 22),
          Text(
            textes.profilePublicDemoNotice,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
