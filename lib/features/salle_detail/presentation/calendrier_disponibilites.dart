import 'package:flutter/material.dart';

import '../../../core/theme/sallio_theme.dart';
import '../../reservation/domain/jour_reservation.dart';

class CalendrierDisponibilites extends StatefulWidget {
  const CalendrierDisponibilites({
    super.key,
    required this.joursDeclares,
    required this.libelleDeclare,
    required this.libelleInconnu,
    required this.libelleNonRenseigne,
  });

  final List<JourReservation> joursDeclares;
  final String libelleDeclare;
  final String libelleInconnu;
  final String libelleNonRenseigne;

  @override
  State<CalendrierDisponibilites> createState() =>
      _CalendrierDisponibilitesState();
}

class _CalendrierDisponibilitesState extends State<CalendrierDisponibilites> {
  late DateTime _moisAffiche;
  DateTime? _jourSelectionne;

  @override
  void initState() {
    super.initState();

    final maintenant = DateTime.now();

    if (widget.joursDeclares.isNotEmpty) {
      final dates =
          widget.joursDeclares
              .map((jour) => DateTime.parse(jour.valeur))
              .toList()
            ..sort();

      _moisAffiche = DateTime(dates.first.year, dates.first.month);
    } else {
      _moisAffiche = DateTime(maintenant.year, maintenant.month);
    }
  }

  String _cleJour(DateTime date) {
    final annee = date.year.toString().padLeft(4, '0');
    final mois = date.month.toString().padLeft(2, '0');
    final jour = date.day.toString().padLeft(2, '0');

    return '$annee-$mois-$jour';
  }

  bool _estDeclare(DateTime date) {
    final cle = _cleJour(date);

    return widget.joursDeclares.any((jour) => jour.valeur == cle);
  }

  void _changerMois(int decalage) {
    setState(() {
      _moisAffiche = DateTime(_moisAffiche.year, _moisAffiche.month + decalage);

      _jourSelectionne = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final localisations = MaterialLocalizations.of(context);

    final premierJour = DateTime(_moisAffiche.year, _moisAffiche.month);

    final nombreJours = DateTime(
      _moisAffiche.year,
      _moisAffiche.month + 1,
      0,
    ).day;

    // Les semaines commencent le lundi.
    final casesAvantPremierJour = premierJour.weekday - 1;

    final joursSemaine = localisations.narrowWeekdays;

    final entetes = [...joursSemaine.sublist(1), joursSemaine.first];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // CALENDRIER SANS DATES RENSEIGNÉES
        if (widget.joursDeclares.isEmpty) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F3F5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.event_busy_outlined, color: Color(0xFF6B7280)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.libelleNonRenseigne,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],

        // NAVIGATION ENTRE LES MOIS
        Row(
          children: [
            IconButton(
              tooltip: localisations.previousMonthTooltip,
              onPressed: () => _changerMois(-1),
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text(
                localisations.formatMonthYear(_moisAffiche),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: SallioColors.primary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            IconButton(
              tooltip: localisations.nextMonthTooltip,
              onPressed: () => _changerMois(1),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),

        const SizedBox(height: 8),

        // EN-TÊTES DES JOURS
        Row(
          children: [
            for (final jour in entetes)
              Expanded(
                child: Center(
                  child: Text(
                    jour,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ),
              ),
          ],
        ),

        const SizedBox(height: 8),

        // GRILLE DU CALENDRIER
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: casesAvantPremierJour + nombreJours,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
          ),
          itemBuilder: (context, index) {
            if (index < casesAvantPremierJour) {
              return const SizedBox.shrink();
            }

            final numeroJour = index - casesAvantPremierJour + 1;

            final date = DateTime(
              _moisAffiche.year,
              _moisAffiche.month,
              numeroJour,
            );

            final declare = _estDeclare(date);

            final selectionne =
                _jourSelectionne != null &&
                _cleJour(_jourSelectionne!) == _cleJour(date);

            // Traduction automatique de la date :
            // français, néerlandais ou anglais.
            final dateLocalisee = localisations.formatFullDate(date);

            final descriptionAccessibilite = [
              dateLocalisee,
              if (declare) widget.libelleDeclare,
              widget.libelleInconnu,
            ].join(', ');

            return Semantics(
              button: true,
              selected: selectionne,
              label: descriptionAccessibilite,
              child: Material(
                color: selectionne
                    ? SallioColors.primary
                    : declare
                    ? const Color(0xFFFFF0DC)
                    : Colors.white,
                borderRadius: BorderRadius.circular(9),
                child: InkWell(
                  borderRadius: BorderRadius.circular(9),
                  onTap: () {
                    setState(() {
                      _jourSelectionne = date;
                    });
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$numeroJour',
                        style: TextStyle(
                          color: selectionne
                              ? Colors.white
                              : SallioColors.primary,
                          fontWeight: declare
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                      if (declare)
                        Icon(
                          Icons.circle,
                          size: 6,
                          color: selectionne
                              ? Colors.white
                              : const Color(0xFFB84A00),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),

        const SizedBox(height: 12),

        // LÉGENDE DES DATES RENSEIGNÉES
        if (widget.joursDeclares.isNotEmpty) ...[
          Row(
            children: [
              const Icon(Icons.circle, size: 10, color: Color(0xFFB84A00)),
              const SizedBox(width: 8),
              Expanded(child: Text(widget.libelleDeclare)),
            ],
          ),

          const SizedBox(height: 10),
        ],

        // DATE SÉLECTIONNÉE AU FORMAT LOCAL
        if (_jourSelectionne != null)
          Text(
            '${localisations.formatFullDate(_jourSelectionne!)}'
            ' — ${widget.libelleInconnu}',
            style: const TextStyle(
              color: SallioColors.primary,
              fontWeight: FontWeight.w600,
            ),
          )
        else if (widget.joursDeclares.isNotEmpty)
          Text(
            widget.libelleInconnu,
            style: const TextStyle(color: Color(0xFF6B7280)),
          ),
      ],
    );
  }
}
