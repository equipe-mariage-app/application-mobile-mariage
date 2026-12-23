import 'package:flutter/material.dart';

import '../../../core/theme/sallio_theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../catalogue/domain/salle.dart';
import '../../reservation/domain/jour_reservation.dart';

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

  String _formaterPrix(int centimes) {
    final euros = centimes / 100;

    if (centimes % 100 == 0) {
      return '${euros.toStringAsFixed(0)} €';
    }

    return '${euros.toStringAsFixed(2).replaceAll('.', ',')} €';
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
                  // PHOTO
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
                              style: const TextStyle(color: Color(0xFF6B7280)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  // NOM DE LA SALLE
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
                      Text(
                        salle.ville,
                        style: const TextStyle(
                          color: Color(0xFF6B7280),
                          fontSize: 15,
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

                  // PRIX
                  Text(
                    textes.detailPricePerDay,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(_formaterPrix(salle.prixJournalierEnCentimes)),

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

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF6E8),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE0A253)),
                    ),
                    child: Row(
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

                  // DATES DÉCLARÉES
                  if (joursDeclares.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    Text(
                      textes.detailDeclaredDates,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final jour in joursDeclares)
                          Chip(label: Text(jour.valeur)),
                      ],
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
