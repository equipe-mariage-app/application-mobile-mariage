import 'package:flutter_test/flutter_test.dart';

import 'package:application_mobile_mariage/features/catalogue/domain/recherche_salles.dart';
import 'package:application_mobile_mariage/features/catalogue/domain/salle.dart';

void main() {
  // Deux salles fictives utilisées pour nos tests.
  const salles = [
    Salle(
      id: '1',
      nom: 'Jardin des Fêtes',
      ville: 'Liège',
      description: 'Grande salle avec jardin',
      capacite: 120,
      prixJournalierEnCentimes: 95000,
    ),
    Salle(
      id: '2',
      nom: 'Atelier des Événements',
      ville: 'Namur',
      description: 'Espace modulable',
      capacite: 40,
      prixJournalierEnCentimes: 45000,
    ),
  ];

  test('Une recherche vide retourne toutes les salles', () {
    final resultats = rechercherSalles(salles, '');

    expect(resultats.length, 2);
  });

  test('La recherche ignore les majuscules et les espaces', () {
    final resultats = rechercherSalles(salles, '  LIÈGE  ');

    expect(resultats.length, 1);
    expect(resultats.first.nom, 'Jardin des Fêtes');
  });

  test('On peut rechercher une salle par son nom', () {
    final resultats = rechercherSalles(salles, 'atelier');

    expect(resultats.length, 1);
    expect(resultats.first.ville, 'Namur');
  });

  test('On peut rechercher dans la description', () {
    final resultats = rechercherSalles(salles, 'modulable');

    expect(resultats.length, 1);
    expect(resultats.first.id, '2');
  });

  test('Une recherche sans résultat retourne une liste vide', () {
    final resultats = rechercherSalles(salles, 'Bruxelles');

    expect(resultats, isEmpty);
  });
}
