import 'package:flutter_test/flutter_test.dart';

import 'package:application_mobile_mariage/features/carte/data/faux_carte_repository.dart';

void main() {
  group('FauxCarteRepository', () {
    test('charge les positions des quatre salles de demo', () async {
      final repository = FauxCarteRepository();

      final positions = await repository.chargerPositions();

      expect(positions, hasLength(4));

      expect(positions.map((position) => position.salleId).toSet(), {
        'salle-demo-1',
        'salle-demo-2',
        'salle-demo-3',
        'salle-demo-4',
      });
    });

    test('chaque position possede des coordonnees valides', () async {
      final repository = FauxCarteRepository();

      final positions = await repository.chargerPositions();

      for (final position in positions) {
        expect(position.latitude, inInclusiveRange(-90, 90));
        expect(position.longitude, inInclusiveRange(-180, 180));
      }
    });

    test('les deux salles de Liege sont selectionnables', () async {
      final repository = FauxCarteRepository();

      final positions = await repository.chargerPositions();

      final salle1 = positions.singleWhere(
        (position) => position.salleId == 'salle-demo-1',
      );

      final salle3 = positions.singleWhere(
        (position) => position.salleId == 'salle-demo-3',
      );

      expect(
        salle1.latitude != salle3.latitude ||
            salle1.longitude != salle3.longitude,
        isTrue,
      );
    });
  });
}
