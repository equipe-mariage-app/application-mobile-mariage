import 'package:flutter/material.dart';

import '../../../core/theme/sallio_theme.dart';
import '../../../l10n/generated/app_localizations.dart';

/// Écran 9 du draw.io : Profil.
///
/// Le nom et le rôle sont provisoires tant que la session
/// et le profil utilisateur (#9 et #35) ne sont pas intégrés.
class ProfilPage extends StatelessWidget {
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

  static const _bleu = SallioColors.primary;
  static const _orange = SallioColors.accent;

  @override
  Widget build(BuildContext context) {
    final textes = AppLocalizations.of(context);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
        children: [
          // TITRE
          Text(
            textes.navProfile,
            style: const TextStyle(
              color: _bleu,
              fontSize: 27,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 24),

          // CARTE IDENTITÉ : MARCIN TZNADel
          Container(
            padding: const EdgeInsets.all(18),
            decoration: _decorationCarte(ombre: true),
            child: Row(
              children: [
                // Avatar M
                const CircleAvatar(
                  radius: 32,
                  backgroundColor: _bleu,
                  child: Text(
                    'M',
                    style: TextStyle(
                      fontSize: 25,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Marcin Tznadel',
                        style: TextStyle(
                          color: _bleu,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),

                      const SizedBox(height: 7),

                      // Badge du rôle
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF7ED),
                          border: Border.all(color: _orange),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          textes.profileClientRole,
                          style: const TextStyle(
                            color: Color(0xFF9A4300),
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // HISTORIQUE ET CONTACTS
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _CarteAcces(
                  icone: Icons.calendar_month_outlined,
                  libelle: textes.reservationHistoryTitle,
                  onTap: onHistorique,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: _CarteAcces(
                  icone: Icons.people_alt_outlined,
                  libelle: textes.profileContacts,
                  couleurIcone: const Color(0xFF6B3FA0),
                  onTap: onContacts,
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // ENCart : DEVENIR PROPRIÉTAIRE
          Material(
            color: _bleu,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              onTap: onDevenirProprietaire,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                textes.profileBecomeOwner,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),

                              const SizedBox(height: 4),

                              Text(
                                textes.profileOwnerSubtitle,
                                style: const TextStyle(
                                  color: Color(0xFFFFB066),
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(width: 12),

                        const CircleAvatar(
                          radius: 34,
                          backgroundColor: _orange,
                          child: Icon(
                            Icons.account_balance_outlined,
                            color: _bleu,
                            size: 31,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          color: _orange,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_forward,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 18),

          // PARAMÈTRES DU COMPTE
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              onTap: onParametres,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                constraints: const BoxConstraints(minHeight: 62),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: _decorationCarte(),
                child: Row(
                  children: [
                    const Icon(Icons.settings_outlined, size: 20),

                    const SizedBox(width: 12),

                    Expanded(child: Text(textes.profileAccountSettings)),

                    const Icon(Icons.chevron_right),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // AVERTISSEMENT : DONNÉES DE DÉMONSTRATION
          Text(
            textes.profileDemoIdentity,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  static BoxDecoration _decorationCarte({bool ombre = false}) {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFFE5E7EB)),
      boxShadow: ombre
          ? const [
              BoxShadow(
                color: Color(0x22000000),
                blurRadius: 5,
                offset: Offset(0, 3),
              ),
            ]
          : null,
    );
  }
}

/// Carte d'accès réutilisée pour Historique et Contacts.
class _CarteAcces extends StatelessWidget {
  const _CarteAcces({
    required this.icone,
    required this.libelle,
    required this.onTap,
    this.couleurIcone = SallioColors.primary,
  });

  final IconData icone;
  final String libelle;
  final VoidCallback onTap;
  final Color couleurIcone;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minHeight: 102),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFE5E7EB)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icone, color: couleurIcone, size: 25),

              const SizedBox(height: 6),

              Text(
                libelle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: SallioColors.primary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
