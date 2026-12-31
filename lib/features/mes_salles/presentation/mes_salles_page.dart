import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/sallio_theme.dart';
import '../../../core/widgets/sallio_primary_button.dart';
import '../../../core/widgets/sallio_text_field.dart';
import '../../../core/widgets/sallio_venue_card.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../catalogue/domain/salle.dart';
import '../../reservation/domain/jour_reservation.dart';
import '../domain/annonce_proprietaire.dart';
import 'mes_salles_providers.dart';

class MesSallesPage extends ConsumerWidget {
  const MesSallesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textes = AppLocalizations.of(context);
    final annonces = ref.watch(mesSallesProvider);

    return Scaffold(
      appBar: AppBar(title: Text(textes.ownerMyVenues)),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: SallioColors.accent,
        foregroundColor: Colors.black,
        onPressed: () => _ouvrirFormulaire(context, ref),
        icon: const Icon(Icons.add),
        label: Text(textes.ownerCreate),
      ),
      body: annonces.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (erreur, pile) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(textes.ownerLoadError),
                const SizedBox(height: 12),
                SallioPrimaryButton(
                  label: textes.ownerRetry,
                  onPressed: () {
                    ref.invalidate(mesSallesProvider);
                  },
                ),
              ],
            ),
          ),
        ),
        data: (liste) {
          if (liste.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(textes.ownerEmpty, textAlign: TextAlign.center),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
            itemCount: liste.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final annonce = liste[index];
              final salle = annonce.salle;
              final locale = Localizations.localeOf(context).toString();

              final prix = NumberFormat.simpleCurrency(
                locale: locale,
                name: 'EUR',
              ).format(salle.prixJournalierEnCentimes / 100);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        annonce.estPubliee
                            ? Icons.check_circle_outline
                            : Icons.edit_note_outlined,
                        color: SallioColors.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        annonce.estPubliee
                            ? textes.ownerPublished
                            : textes.ownerDraft,
                        style: const TextStyle(
                          color: SallioColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Carte partagée avec le catalogue #29.
                  SallioVenueCard(
                    name: salle.nom,
                    city: salle.ville,
                    pricePerDay: salle.prixJournalierEnCentimes / 100,
                    priceLabel: prix,
                    capacity: salle.capacite,
                    capacityLabel: textes.detailCapacityPeople(salle.capacite),
                    unavailableImageLabel: textes.detailPhotoUnavailable,
                    onTap: () =>
                        _ouvrirFormulaire(context, ref, annonce: annonce),
                  ),

                  const SizedBox(height: 8),
                  Text(
                    annonce.joursDeclares.isEmpty
                        ? textes.ownerDatesEmpty
                        : textes.ownerDatesCount(annonce.joursDeclares.length),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () =>
                        _ouvrirFormulaire(context, ref, annonce: annonce),
                    icon: const Icon(Icons.edit_outlined),
                    label: Text(textes.ownerEdit),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _ouvrirFormulaire(
    BuildContext context,
    WidgetRef ref, {
    AnnonceProprietaire? annonce,
  }) async {
    final enregistre = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => FormulaireSallePage(annonceInitiale: annonce),
      ),
    );

    if (enregistre == true) {
      ref.invalidate(mesSallesProvider);
    }
  }
}

class FormulaireSallePage extends ConsumerStatefulWidget {
  const FormulaireSallePage({super.key, this.annonceInitiale});

  final AnnonceProprietaire? annonceInitiale;

  @override
  ConsumerState<FormulaireSallePage> createState() =>
      _FormulaireSallePageState();
}

class _FormulaireSallePageState extends ConsumerState<FormulaireSallePage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nom;
  late final TextEditingController _ville;
  late final TextEditingController _description;
  late final TextEditingController _capacite;
  late final TextEditingController _prix;

  late final List<JourReservation> _dates;
  bool _enregistrementEnCours = false;

  @override
  void initState() {
    super.initState();

    final salle = widget.annonceInitiale?.salle;

    _nom = TextEditingController(text: salle?.nom ?? '');
    _ville = TextEditingController(text: salle?.ville ?? '');
    _description = TextEditingController(text: salle?.description ?? '');
    _capacite = TextEditingController(
      text: salle == null ? '' : '${salle.capacite}',
    );
    _prix = TextEditingController(
      text: salle == null
          ? ''
          : (salle.prixJournalierEnCentimes / 100).toStringAsFixed(2),
    );

    _dates = List<JourReservation>.from(
      widget.annonceInitiale?.joursDeclares ?? const [],
    )..sort((a, b) => a.valeur.compareTo(b.valeur));
  }

  @override
  void dispose() {
    _nom.dispose();
    _ville.dispose();
    _description.dispose();
    _capacite.dispose();
    _prix.dispose();
    super.dispose();
  }

  int? _prixEnCentimes(String valeur) {
    final normalise = valeur.trim().replaceAll(',', '.');

    if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(normalise)) {
      return null;
    }

    final morceaux = normalise.split('.');
    final euros = int.tryParse(morceaux.first);

    if (euros == null) return null;

    final decimales = morceaux.length == 1
        ? 0
        : int.parse(morceaux[1].padRight(2, '0'));

    return euros * 100 + decimales;
  }

  String _cleDate(DateTime date) {
    final annee = date.year.toString().padLeft(4, '0');
    final mois = date.month.toString().padLeft(2, '0');
    final jour = date.day.toString().padLeft(2, '0');

    return '$annee-$mois-$jour';
  }

  Future<void> _ajouterDate() async {
    final maintenant = DateTime.now();

    final date = await showDatePicker(
      context: context,
      initialDate: maintenant,
      firstDate: DateTime(maintenant.year, maintenant.month, maintenant.day),
      lastDate: DateTime(2100),
    );

    if (date == null || !mounted) return;

    final jour = JourReservation.parse(_cleDate(date));

    if (!_dates.contains(jour)) {
      setState(() {
        _dates.add(jour);
        _dates.sort((a, b) => a.valeur.compareTo(b.valeur));
      });
    }
  }

  Future<void> _enregistrer({required bool publier}) async {
    if (_enregistrementEnCours) return;

    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _enregistrementEnCours = true;
    });

    try {
      final repository = ref.read(mesSallesRepositoryProvider);

      final id =
          widget.annonceInitiale?.salle.id ??
          await repository.nouvelIdentifiant();

      final salle = Salle(
        id: id,
        nom: _nom.text.trim(),
        ville: _ville.text.trim(),
        description: _description.text.trim(),
        capacite: int.parse(_capacite.text.trim()),
        prixJournalierEnCentimes: _prixEnCentimes(_prix.text)!,
      );

      await repository.enregistrerAnnonce(
        AnnonceProprietaire(
          salle: salle,
          estPubliee: publier,
          joursDeclares: List<JourReservation>.unmodifiable(_dates),
        ),
      );

      if (!mounted) return;

      Navigator.of(context).pop(true);
    } catch (erreur) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).ownerSaveError)),
      );
    } finally {
      if (mounted) {
        setState(() {
          _enregistrementEnCours = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textes = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.annonceInitiale == null
              ? textes.ownerCreate
              : textes.ownerEditTitle,
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SallioTextField(
                label: textes.ownerName,
                controller: _nom,
                prefixIcon: Icons.business_outlined,
                validator: (valeur) {
                  if (valeur == null || valeur.trim().isEmpty) {
                    return textes.ownerNameRequired;
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              SallioTextField(
                label: textes.ownerCity,
                controller: _ville,
                prefixIcon: Icons.location_on_outlined,
                validator: (valeur) {
                  if (valeur == null || valeur.trim().isEmpty) {
                    return textes.ownerCityRequired;
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // SallioTextField ne propose pas encore maxLines.
              // On garde donc TextFormField avec le thème #28.
              TextFormField(
                controller: _description,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: textes.ownerDescription,
                  prefixIcon: const Icon(Icons.notes_outlined),
                ),
                validator: (valeur) {
                  if (valeur == null || valeur.trim().isEmpty) {
                    return textes.ownerDescriptionRequired;
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              SallioTextField(
                label: textes.ownerCapacity,
                controller: _capacite,
                keyboardType: TextInputType.number,
                prefixIcon: Icons.people_outline,
                validator: (valeur) {
                  final nombre = int.tryParse(valeur?.trim() ?? '');
                  if (nombre == null || nombre <= 0) {
                    return textes.ownerCapacityInvalid;
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              SallioTextField(
                label: textes.ownerPrice,
                controller: _prix,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                prefixIcon: Icons.euro_outlined,
                validator: (valeur) {
                  final centimes = _prixEnCentimes(valeur ?? '');
                  if (centimes == null || centimes <= 0) {
                    return textes.ownerPriceInvalid;
                  }
                  return null;
                },
              ),

              const SizedBox(height: 28),

              Text(
                textes.ownerDatesOptional,
                style: Theme.of(context).textTheme.titleLarge,
              ),

              const SizedBox(height: 8),

              Text(textes.ownerDatesHelp),

              const SizedBox(height: 12),

              OutlinedButton.icon(
                onPressed: _enregistrementEnCours ? null : _ajouterDate,
                icon: const Icon(Icons.event_outlined),
                label: Text(textes.ownerAddDate),
              ),

              const SizedBox(height: 8),

              if (_dates.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(textes.ownerDatesEmpty),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final jour in _dates)
                      InputChip(
                        label: Text(
                          DateFormat.yMMMd(
                            locale,
                          ).format(DateTime.parse(jour.valeur)),
                        ),
                        onDeleted: _enregistrementEnCours
                            ? null
                            : () {
                                setState(() {
                                  _dates.remove(jour);
                                });
                              },
                      ),
                  ],
                ),

              const SizedBox(height: 32),

              if (_enregistrementEnCours)
                const Center(child: CircularProgressIndicator())
              else ...[
                // Bouton commun de l'issue #28.
                SallioPrimaryButton(
                  label: textes.ownerPublish,
                  onPressed: () {
                    _enregistrer(publier: true);
                  },
                ),

                const SizedBox(height: 10),

                OutlinedButton(
                  onPressed: () {
                    _enregistrer(publier: false);
                  },
                  child: Text(textes.ownerSaveDraft),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
