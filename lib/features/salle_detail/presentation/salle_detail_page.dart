import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/sallio_theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../catalogue/domain/salle.dart';
import '../../reservation/domain/jour_reservation.dart';
import 'calendrier_disponibilites.dart';

class SalleDetailPage extends StatelessWidget {
  const SalleDetailPage({
    super.key,
    required this.salle,
    required this.onReserver,
    this.joursDeclares = const [],
  });

  final Salle salle;
  final ValueChanged<Salle> onReserver;
  final List<JourReservation> joursDeclares;

  String _formaterPrix(BuildContext context, int centimes) {
    final locale = Localizations.localeOf(context).toString();

    return NumberFormat.simpleCurrency(
      locale: locale,
      name: 'EUR',
    ).format(centimes / 100);
  }

  @override
  Widget build(BuildContext context) {
    final textes = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(textes.detailTitle),
        backgroundColor: Colors.white,
        foregroundColor: SallioColors.primary,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // PHOTO : emplacement provisoire.
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Container(
                        color: const Color(0xFFF1F3F5),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.image_outlined,
                              size: 58,
                              color: Color(0xFF6B7280),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              textes.detailPhotoUnavailable,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Color(0xFF6B7280)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  // NOM
                  Text(
                    salle.nom,
                    style: const TextStyle(
                      color: SallioColors.primary,
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 7),

                  // VILLE
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 18,
                        color: Color(0xFF6B7280),
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          salle.ville,
                          style: const TextStyle(
                            color: Color(0xFF6B7280),
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // CAPACITÉ
                  Text(
                    textes.detailCapacity,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(textes.detailCapacityPeople(salle.capacite)),

                  const SizedBox(height: 20),

                  // PRIX LOCALISÉ
                  Text(
                    textes.detailPricePerDay,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(_formaterPrix(context, salle.prixJournalierEnCentimes)),

                  const SizedBox(height: 24),

                  // DESCRIPTION
                  Text(
                    textes.detailDescription,
                    style: const TextStyle(
                      color: SallioColors.primary,
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    salle.description.isEmpty
                        ? textes.detailNoDescription
                        : salle.description,
                    style: const TextStyle(height: 1.5, fontSize: 15),
                  ),

                  const SizedBox(height: 28),

                  // DISPONIBILITÉS
                  Text(
                    textes.detailAvailability,
                    style: const TextStyle(
                      color: SallioColors.primary,
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // CALENDRIER
                  CalendrierDisponibilites(
                    joursDeclares: joursDeclares,
                    libelleDeclare: textes.detailDeclaredDates,
                    libelleInconnu: textes.detailAvailabilityUnknown,
                    libelleNonRenseigne: textes.detailAvailabilityNotProvided,
                  ),

                  // Message explicatif uniquement lorsque
                  // des dates sont renseignées.
                  //
                  // Sans date, le calendrier affiche déjà
                  // "Disponibilités non renseignées".
                  if (joursDeclares.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF6E8),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE0A253)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.help_outline,
                            color: Color(0xFF8A4700),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              textes.detailAvailabilityUnknown,
                              style: const TextStyle(
                                color: Color(0xFF8A4700),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),
                ],
              ),
            ),

            // BOUTON RÉSERVER
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => onReserver(salle),
                  style: FilledButton.styleFrom(
                    backgroundColor: SallioColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(textes.detailBook),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
