import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/sallio_theme.dart';
import '../../../core/widgets/sallio_primary_button.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/reservation_repository.dart';
import 'reservation_providers.dart';

class HistoriqueReservationsPage extends ConsumerWidget {
  const HistoriqueReservationsPage({super.key});

  String _libelleStatut(AppLocalizations textes, StatutReservation statut) {
    switch (statut) {
      case StatutReservation.enAttente:
        return textes.reservationStatusPending;
      case StatutReservation.confirmee:
        return textes.reservationStatusConfirmed;
      case StatutReservation.refusee:
        return textes.reservationStatusRejected;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textes = AppLocalizations.of(context);
    final reservations = ref.watch(mesReservationsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(textes.reservationHistoryTitle)),
      body: reservations.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (erreur, pile) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  textes.reservationErrorGeneric,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                SallioPrimaryButton(
                  label: textes.reservationRetry,
                  onPressed: () {
                    ref.invalidate(mesReservationsProvider);
                  },
                ),
              ],
            ),
          ),
        ),
        data: (donnees) {
          if (donnees.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.event_busy_outlined,
                      size: 60,
                      color: SallioColors.primary,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      textes.reservationHistoryEmpty,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          final liste = List<Reservation>.from(donnees)
            ..sort((a, b) => b.jour.valeur.compareTo(a.jour.valeur));

          final aujourdHui = DateUtils.dateOnly(DateTime.now());

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(mesReservationsProvider);

              await ref.read(mesReservationsProvider.future);
            },
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: liste.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final reservation = liste[index];

                final date = DateTime.parse(
                  '${reservation.jour.valeur}T00:00:00',
                );

                final estPassee = date.isBefore(aujourdHui);
                final estAujourdhui = DateUtils.isSameDay(date, aujourdHui);

                final periode = estPassee
                    ? textes.reservationPast
                    : estAujourdhui
                    ? textes.reservationToday
                    : textes.reservationUpcoming;

                final salleAsync = ref.watch(
                  reservationSalleProvider(reservation.salleId),
                );

                final nomSalle = salleAsync.maybeWhen(
                  data: (salle) => salle?.nom ?? reservation.salleId,
                  orElse: () => reservation.salleId,
                );

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.business_outlined,
                              color: SallioColors.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                nomSalle,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        Row(
                          children: [
                            const Icon(Icons.event_outlined, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                MaterialLocalizations.of(
                                  context,
                                ).formatFullDate(date),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            Chip(
                              label: Text(
                                _libelleStatut(textes, reservation.statut),
                              ),
                            ),
                            Chip(label: Text(periode)),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
