import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/sallio_theme.dart';
import '../../../core/widgets/sallio_primary_button.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../catalogue/domain/salle.dart';
import '../domain/jour_reservation.dart';
import '../domain/reservation_repository.dart';
import 'historique_reservations_page.dart';
import 'reservation_providers.dart';

class ReservationDemarragePage extends StatefulWidget {
  const ReservationDemarragePage({super.key, required this.salle});

  final Salle salle;

  @override
  State<ReservationDemarragePage> createState() =>
      _ReservationDemarragePageState();
}

class _ReservationDemarragePageState extends State<ReservationDemarragePage> {
  static int _compteurTentatives = 0;

  DateTime? _dateSelectionnee;
  Reservation? _reservationEnvoyee;
  bool _envoiEnCours = false;

  late final String _tentativeId;

  @override
  void initState() {
    super.initState();

    // Identifiant stable pour les répétitions d'envoi
    // de cette même demande.
    _compteurTentatives++;

    _tentativeId =
        '${DateTime.now().microsecondsSinceEpoch}-'
        '$_compteurTentatives';
  }

  String _cleJour(DateTime date) {
    final annee = date.year.toString().padLeft(4, '0');
    final mois = date.month.toString().padLeft(2, '0');
    final jour = date.day.toString().padLeft(2, '0');

    return '$annee-$mois-$jour';
  }

  Future<void> _choisirDate() async {
    if (_envoiEnCours || _reservationEnvoyee != null) return;

    final maintenant = DateTime.now();
    final aujourdHui = DateUtils.dateOnly(maintenant);

    final date = await showDatePicker(
      context: context,
      initialDate: _dateSelectionnee ?? aujourdHui,
      firstDate: aujourdHui,
      lastDate: DateTime(2100),
    );

    if (!mounted || date == null) return;

    setState(() {
      _dateSelectionnee = date;
    });
  }

  String _messageErreur(AppLocalizations textes, ErreurReservation erreur) {
    switch (erreur) {
      case ErreurReservation.compteActifRequis:
        return textes.reservationErrorAccount;
      case ErreurReservation.accesRefuse:
        return textes.reservationErrorAccess;
      case ErreurReservation.salleIntrouvable:
        return textes.reservationErrorVenue;
      case ErreurReservation.jourIndisponible:
        return textes.reservationErrorDay;
      case ErreurReservation.lectureOuEcritureImpossible:
        return textes.reservationErrorGeneric;
    }
  }

  Future<void> _envoyerDemande() async {
    if (_envoiEnCours || _reservationEnvoyee != null) return;

    final textes = AppLocalizations.of(context);
    final date = _dateSelectionnee;

    if (date == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(textes.reservationDayRequired)));
      return;
    }

    // Vérification côté interface, en complément
    // des validations que le backend devra effectuer.
    if (DateUtils.dateOnly(date).isBefore(DateUtils.dateOnly(DateTime.now()))) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(textes.reservationErrorDay)));
      return;
    }

    setState(() {
      _envoiEnCours = true;
    });

    try {
      final container = ProviderScope.containerOf(context, listen: false);

      final repository = container.read(reservationRepositoryProvider);

      final resultat = await repository.demander(
        // On réutilise exactement la salle transmise par #45.
        salleId: widget.salle.id,
        jour: JourReservation.parse(_cleJour(date)),
        tentativeId: _tentativeId,
      );

      if (!mounted) return;

      container.invalidate(mesReservationsProvider);

      setState(() {
        _reservationEnvoyee = resultat;
      });
    } on ReservationException catch (erreur) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_messageErreur(textes, erreur.erreur))),
      );
    } catch (erreur) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(textes.reservationErrorGeneric)));
    } finally {
      if (mounted) {
        setState(() {
          _envoiEnCours = false;
        });
      }
    }
  }

  void _voirHistorique() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const HistoriqueReservationsPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textes = AppLocalizations.of(context);

    final date = _dateSelectionnee;

    final libelleDate = date == null
        ? textes.reservationChooseDay
        : MaterialLocalizations.of(context).formatFullDate(date);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(textes.reservationTitle),
        backgroundColor: Colors.white,
        foregroundColor: SallioColors.primary,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              textes.reservationPrepare,
              style: Theme.of(context).textTheme.headlineMedium,
            ),

            const SizedBox(height: 20),

            Text(
              textes.reservationSelectedVenue,
              style: Theme.of(context).textTheme.titleMedium,
            ),

            const SizedBox(height: 8),

            Text(
              widget.salle.nom,
              style: Theme.of(context).textTheme.titleLarge,
            ),

            const SizedBox(height: 8),

            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  color: SallioColors.primary,
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(widget.salle.ville)),
              ],
            ),

            const SizedBox(height: 24),

            Text(
              textes.reservationChooseDay,
              style: Theme.of(context).textTheme.titleMedium,
            ),

            const SizedBox(height: 12),

            OutlinedButton.icon(
              onPressed: _envoiEnCours || _reservationEnvoyee != null
                  ? null
                  : _choisirDate,
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text(libelleDate),
            ),

            const SizedBox(height: 24),

            if (_reservationEnvoyee == null) ...[
              SallioPrimaryButton(
                label: _envoiEnCours
                    ? textes.reservationSending
                    : textes.reservationSend,
                onPressed: _envoiEnCours ? null : _envoyerDemande,
              ),
            ] else ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check_circle_outline,
                        color: SallioColors.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Text(textes.reservationSent)),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              SallioPrimaryButton(
                label: textes.reservationViewHistory,
                onPressed: _voirHistorique,
              ),
            ],

            const SizedBox(height: 20),

            Card(
              color: Theme.of(context).colorScheme.surface,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline),
                    const SizedBox(width: 12),
                    Expanded(child: Text(textes.reservationDemoWarning)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
