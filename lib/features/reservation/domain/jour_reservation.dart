/// Jour civil du lieu de l’événement. Aucun horaire ni fuseau n’est stocké.
final class JourReservation {
  factory JourReservation.parse(String valeur) {
    final date = DateTime.tryParse('${valeur}T00:00:00Z');
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(valeur) ||
        date == null ||
        date.year < 1 ||
        date.toIso8601String().substring(0, 10) != valeur) {
      throw FormatException(
        'Jour invalide. Format attendu : AAAA-MM-JJ.',
        valeur,
      );
    }
    return JourReservation._(valeur);
  }

  const JourReservation._(this.valeur);

  final String valeur;

  @override
  bool operator ==(Object other) =>
      other is JourReservation && other.valeur == valeur;

  @override
  int get hashCode => valeur.hashCode;
}
