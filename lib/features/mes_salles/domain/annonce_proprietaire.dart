import '../../catalogue/domain/salle.dart';
import '../../reservation/domain/jour_reservation.dart';

class AnnonceProprietaire {
  const AnnonceProprietaire({
    required this.salle,
    required this.estPubliee,
    required this.joursDeclares,
  });

  final Salle salle;
  final bool estPubliee;
  final List<JourReservation> joursDeclares;
}
