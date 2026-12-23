import 'package:flutter/material.dart';

import '../../../core/theme/sallio_theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../catalogue/domain/salle.dart';

/// Première étape du parcours de réservation.
///
/// La salle sélectionnée est conservée.
/// Aucune réservation n'est envoyée au serveur.
class ReservationDemarragePage extends StatelessWidget {
  const ReservationDemarragePage({super.key, required this.salle});

  final Salle salle;

  @override
  Widget build(BuildContext context) {
    final textes = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(textes.reservationTitle),
        backgroundColor: Colors.white,
        foregroundColor: SallioColors.primary,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                textes.reservationPrepare,
                style: const TextStyle(
                  color: SallioColors.primary,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                textes.reservationSelectedVenue,
                style: const TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
              ),
              const SizedBox(height: 8),
              Text(
                salle.nom,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                salle.ville,
                style: const TextStyle(color: Color(0xFF6B7280)),
              ),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline),
                      const SizedBox(width: 12),
                      Expanded(child: Text(textes.reservationNotConnected)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
