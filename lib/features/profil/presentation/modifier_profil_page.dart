import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/sallio_theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/profil_utilisateur.dart';
import 'profil_providers.dart';

class ModifierProfilPage extends ConsumerWidget {
  const ModifierProfilPage({super.key, required this.onRetour});

  final VoidCallback onRetour;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textes = AppLocalizations.of(context);
    final profilAsync = ref.watch(profilUtilisateurProvider);

    return SafeArea(
      child: profilAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (erreur, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(textes.reservationErrorGeneric),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () {
                    ref.invalidate(profilUtilisateurProvider);
                  },
                  child: Text(textes.ownerRetry),
                ),
              ],
            ),
          ),
        ),
        data: (profil) => _FormulaireProfil(
          key: ValueKey(profil.id),
          profilInitial: profil,
          onRetour: onRetour,
        ),
      ),
    );
  }
}

class _FormulaireProfil extends ConsumerStatefulWidget {
  const _FormulaireProfil({
    super.key,
    required this.profilInitial,
    required this.onRetour,
  });

  final ProfilUtilisateur profilInitial;
  final VoidCallback onRetour;

  @override
  ConsumerState<_FormulaireProfil> createState() => _FormulaireProfilState();
}

class _FormulaireProfilState extends ConsumerState<_FormulaireProfil> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _prenomController;
  late final TextEditingController _nomController;
  late final TextEditingController _emailController;

  bool _enregistrement = false;

  @override
  void initState() {
    super.initState();

    _prenomController = TextEditingController(
      text: widget.profilInitial.prenom,
    );
    _nomController = TextEditingController(text: widget.profilInitial.nom);
    _emailController = TextEditingController(text: widget.profilInitial.email);
  }

  @override
  void dispose() {
    _prenomController.dispose();
    _nomController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _enregistrer() async {
    if (!_formKey.currentState!.validate() || _enregistrement) {
      return;
    }

    setState(() {
      _enregistrement = true;
    });

    final textes = AppLocalizations.of(context);

    final profilModifie = widget.profilInitial.copyWith(
      prenom: _prenomController.text.trim(),
      nom: _nomController.text.trim(),
      email: _emailController.text.trim(),
    );

    try {
      await ref.read(profilRepositoryProvider).enregistrerProfil(profilModifie);

      ref.invalidate(profilUtilisateurProvider);

      if (!mounted) return;

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(textes.profileEditDemoSaved)));
    } catch (erreur) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(textes.reservationErrorGeneric)));
    } finally {
      if (mounted) {
        setState(() {
          _enregistrement = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textes = AppLocalizations.of(context);

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Row(
          children: [
            IconButton(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: widget.onRetour,
              icon: const Icon(Icons.arrow_back, color: SallioColors.primary),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                textes.profileEditTitle,
                style: const TextStyle(
                  color: SallioColors.primary,
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Center(
          child: CircleAvatar(
            radius: 36,
            backgroundColor: SallioColors.primary,
            child: Text(
              widget.profilInitial.initiale,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 28),
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _prenomController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: textes.profileEditFirstName,
                ),
                validator: (valeur) {
                  if (valeur == null || valeur.trim().isEmpty) {
                    return textes.profileEditRequired;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nomController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: textes.profileEditLastName,
                ),
                validator: (valeur) {
                  if (valeur == null || valeur.trim().isEmpty) {
                    return textes.profileEditRequired;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(labelText: textes.profileEditEmail),
                validator: (valeur) {
                  final email = valeur?.trim() ?? '';

                  if (email.isEmpty) {
                    return textes.profileEditRequired;
                  }

                  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
                    return textes.profileEditInvalidEmail;
                  }

                  return null;
                },
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _enregistrement ? null : _enregistrer,
                child: Text(
                  _enregistrement
                      ? textes.reservationSending
                      : textes.profileEditSave,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          textes.profileEditDemoNotice,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
