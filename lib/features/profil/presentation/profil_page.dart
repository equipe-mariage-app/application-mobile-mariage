import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/sallio_theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/profil_utilisateur.dart';
import 'profil_providers.dart';

class ProfilPage extends ConsumerWidget {
  const ProfilPage({
    super.key,
    required this.onHistorique,
    required this.onContacts,
    required this.onDevenirProprietaire,
    required this.onParametres,
  });

  final VoidCallback onHistorique;
  final VoidCallback onContacts;
  final VoidCallback onDevenirProprietaire;
  final VoidCallback onParametres;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textes = AppLocalizations.of(context);
    final profilAsync = ref.watch(profilUtilisateurProvider);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 12),
          Text(
            textes.navProfile,
            style: const TextStyle(
              color: SallioColors.primary,
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 24),

          profilAsync.when(
            loading: () => const Card(
              child: Padding(
                padding: EdgeInsets.all(28),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
            error: (erreur, stackTrace) => Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(textes.reservationErrorGeneric),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () {
                        ref.invalidate(profilUtilisateurProvider);
                      },
                      child: Text(textes.ownerRetry),
                    ),
                  ],
                ),
              ),
            ),
            data: (profil) => _CarteIdentite(profil: profil),
          ),

          const SizedBox(height: 22),

          Row(
            children: [
              Expanded(
                child: _CarteAcces(
                  icone: Icons.history,
                  titre: textes.reservationHistoryTitle,
                  onTap: onHistorique,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _CarteAcces(
                  icone: Icons.contacts_outlined,
                  titre: textes.profileContacts,
                  onTap: onContacts,
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          Material(
            color: SallioColors.primary,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              onTap: onDevenirProprietaire,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    const Icon(
                      Icons.storefront_outlined,
                      color: SallioColors.accent,
                      size: 32,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            textes.profileBecomeOwner,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 17,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            textes.profileOwnerSubtitle,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_ios,
                      color: Colors.white,
                      size: 17,
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 22),

          Card(
            color: SallioColors.surface,
            child: ListTile(
              leading: const Icon(
                Icons.settings_outlined,
                color: SallioColors.primary,
              ),
              title: Text(textes.profileAccountSettings),
              trailing: const Icon(Icons.chevron_right),
              onTap: onParametres,
            ),
          ),

          const SizedBox(height: 18),

          Text(
            textes.profileDemoIdentity,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _CarteIdentite extends StatelessWidget {
  const _CarteIdentite({required this.profil});

  final ProfilUtilisateur profil;

  @override
  Widget build(BuildContext context) {
    final textes = AppLocalizations.of(context);

    return Card(
      color: SallioColors.surface,
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            CircleAvatar(
              radius: 34,
              backgroundColor: SallioColors.primary,
              child: Text(
                profil.initiale,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              profil.nomComplet,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1E6),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                profil.estProprietaire
                    ? textes.profileOwnerRole
                    : textes.profileClientRole,
                style: const TextStyle(
                  color: SallioColors.accent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CarteAcces extends StatelessWidget {
  const _CarteAcces({
    required this.icone,
    required this.titre,
    required this.onTap,
  });

  final IconData icone;
  final String titre;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: SallioColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          constraints: const BoxConstraints(minHeight: 116),
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icone, color: SallioColors.primary, size: 30),
              const SizedBox(height: 12),
              Text(
                titre,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: SallioColors.primary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
