import 'package:application_mobile_mariage/features/reservation/domain/jour_reservation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('conserve un jour civil valide et compare les valeurs', () {
    final jour = JourReservation.parse('2028-02-29');

    expect(jour.valeur, '2028-02-29');
    expect(jour, JourReservation.parse('2028-02-29'));
  });

  test('rejette les dates normalisées et les valeurs horodatées', () {
    for (final valeur in ['2027-02-29', '2027-1-01', '2027-01-01T00:00:00Z']) {
      expect(() => JourReservation.parse(valeur), throwsFormatException);
    }
  });
}
