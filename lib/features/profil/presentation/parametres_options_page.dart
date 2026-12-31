import 'package:flutter/material.dart';

import '../../../core/theme/sallio_theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'centre_aide_page.dart';
import 'modifier_profil_page.dart';
import 'page_information_page.dart';
import 'profil_public_page.dart';

enum _VueParametres {
  menu,
  modificationProfil,
  aide,
  profilPublic,
  confidentialite,
  conditions,
}

class ParametresOptionsPage extends StatefulWidget {
  const ParametresOptionsPage({super.key, required this.onPublierSalle});

  final VoidCallback onPublierSalle;

  @override
  State<ParametresOptionsPage> createState() => _ParametresOptionsPageState();
}

class _ParametresOptionsPageState extends State<ParametresOptionsPage> {
  _VueParametres _vue = _VueParametres.menu;

  void _ouvrir(_VueParametres vue) {
    setState(() {
      _vue = vue;
    });
  }

  void _retourMenu() {
    setState(() {
      _vue = _VueParametres.menu;
    });
  }

  void _indisponible() {
    final textes = AppLocalizations.of(context);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(textes.screenUnavailable)));
  }

  @override
  Widget build(BuildContext context) {
    final textes = AppLocalizations.of(context);

    switch (_vue) {
      case _VueParametres.modificationProfil:
        return ModifierProfilPage(onRetour: _retourMenu);

      case _VueParametres.aide:
        return CentreAidePage(onRetour: _retourMenu);

      case _VueParametres.profilPublic:
        return ProfilPublicPage(onRetour: _retourMenu);

      case _VueParametres.confidentialite:
        return PageInformationPage(
          titre: textes.settingsPrivacy,
          introduction: textes.profilePrivacyProvisional,
          details: textes.profilePrivacyDetails,
          icone: Icons.privacy_tip_outlined,
          onRetour: _retourMenu,
        );

      case _VueParametres.conditions:
        return PageInformationPage(
          titre: textes.settingsTerms,
          introduction: textes.profileTermsProvisional,
          details: textes.profileTermsDetails,
          icone: Icons.description_outlined,
          onRetour: _retourMenu,
        );

      case _VueParametres.menu:
        return _construireMenu(context, textes);
    }
  }

  Widget _construireMenu(BuildContext context, AppLocalizations textes) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
        children: [
          Text(
            textes.settingsTitle,
            style: const TextStyle(
              color: SallioColors.primary,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 24),

          Material(
            color: const Color(0xFFFFF3E9),
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              onTap: widget.onPublierSalle,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  border: Border.all(color: SallioColors.accent, width: 1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 21,
                      backgroundColor: SallioColors.accent,
                      child: Icon(Icons.add, color: Colors.white, size: 25),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            textes.settingsPublishVenue,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: SallioColors.primary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            textes.settingsPublishVenueSubtitle,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF68717B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 18),

          _LigneOption(
            icone: Icons.person,
            couleur: const Color(0xFF665093),
            titre: textes.profileAccountSettings,
            onTap: () => _ouvrir(_VueParametres.modificationProfil),
          ),
          _LigneOption(
            icone: Icons.help_outline,
            couleur: const Color(0xFFE44470),
            titre: textes.settingsHelpCenter,
            onTap: () => _ouvrir(_VueParametres.aide),
          ),
          _LigneOption(
            icone: Icons.public,
            couleur: const Color(0xFF53616D),
            titre: textes.settingsPublicProfile,
            onTap: () => _ouvrir(_VueParametres.profilPublic),
          ),
          _LigneOption(
            icone: Icons.lock_outline,
            couleur: const Color(0xFFDC9C30),
            titre: textes.settingsPrivacy,
            onTap: () => _ouvrir(_VueParametres.confidentialite),
          ),
          _LigneOption(
            icone: Icons.card_giftcard,
            couleur: SallioColors.accent,
            titre: textes.settingsReferOwner,
            onTap: _indisponible,
          ),
          _LigneOption(
            icone: Icons.description_outlined,
            couleur: const Color(0xFF8995A5),
            titre: textes.settingsTerms,
            onTap: () => _ouvrir(_VueParametres.conditions),
          ),

          const SizedBox(height: 14),

          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 8),
            leading: const Icon(
              Icons.logout,
              size: 19,
              color: Color(0xFFB91C1C),
            ),
            title: Text(
              textes.settingsLogout,
              style: const TextStyle(
                color: Color(0xFFB91C1C),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            // La déconnexion réelle appartient à #9.
            onTap: _indisponible,
          ),
        ],
      ),
    );
  }
}

class _LigneOption extends StatelessWidget {
  const _LigneOption({
    required this.icone,
    required this.couleur,
    required this.titre,
    required this.onTap,
  });

  final IconData icone;
  final Color couleur;
  final String titre;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 8),
          leading: SizedBox(
            width: 24,
            child: Icon(icone, size: 19, color: couleur),
          ),
          title: Text(
            titre,
            style: const TextStyle(fontSize: 14, color: SallioColors.primary),
          ),
          trailing: const Icon(
            Icons.chevron_right,
            size: 18,
            color: Color(0xFF65717B),
          ),
          onTap: onTap,
        ),
        const Divider(
          height: 1,
          thickness: 0.6,
          indent: 8,
          endIndent: 8,
          color: Color(0xFFE4E7EB),
        ),
      ],
    );
  }
}
