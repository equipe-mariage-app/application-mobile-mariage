import 'package:flutter_test/flutter_test.dart';

import 'package:application_mobile_mariage/features/profil/data/faux_profil_repository.dart';
import 'package:application_mobile_mariage/features/profil/domain/profil_utilisateur.dart';

void main() {
  group('FauxProfilRepository', () {
    test('charge le profil de demonstration', () async {
      final repository = FauxProfilRepository();

      final profil = await repository.chargerProfil();

      expect(profil.prenom, 'Marcin');
      expect(profil.nom, 'Tznadel');
      expect(profil.nomComplet, 'Marcin Tznadel');
      expect(profil.initiale, 'M');
      expect(profil.estProprietaire, isFalse);
    });

    test('conserve les modifications en memoire', () async {
      final repository = FauxProfilRepository();
      final initial = await repository.chargerProfil();

      final modifie = initial.copyWith(
        prenom: 'Alex',
        nom: 'Martin',
        email: 'alex@example.com',
      );

      await repository.enregistrerProfil(modifie);

      final recharge = await repository.chargerProfil();

      expect(recharge.prenom, 'Alex');
      expect(recharge.nom, 'Martin');
      expect(recharge.email, 'alex@example.com');
      expect(recharge.id, initial.id);
    });

    test('refuse un identifiant de profil different', () async {
      final repository = FauxProfilRepository();

      const autreProfil = ProfilUtilisateur(
        id: 'autre-compte',
        prenom: 'Alex',
        nom: 'Martin',
        email: 'alex@example.com',
        estProprietaire: false,
      );

      await expectLater(
        repository.enregistrerProfil(autreProfil),
        throwsA(isA<StateError>()),
      );
    });
  });
}
