import 'package:flutter_test/flutter_test.dart';

import 'package:application_mobile_mariage/features/catalogue/domain/filtrer_salles.dart';
import 'package:application_mobile_mariage/features/catalogue/domain/salle.dart';

void main() {
  // Deux salles fictives pour nos tests.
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
      description: 'Espace pour séminaires',
      capacite: 40,
      prixJournalierEnCentimes: 45000,
    ),
  ];

  // Types d'événements associés aux salles de test.
  const typesParSalle = <String, Set<TypeEvenement>>{
    '1': {TypeEvenement.mariage, TypeEvenement.anniversaire},
    '2': {TypeEvenement.seminaire},
  };

  test('Sans filtre, toutes les salles sont retournées', () {
    final resultats = filtrerSalles(
      salles: salles,
      recherche: '',
      typesParSalle: typesParSalle,
    );

    expect(resultats.length, 2);
  });

  test('Le filtre mariage retourne la bonne salle', () {
    final resultats = filtrerSalles(
      salles: salles,
      recherche: '',
      typesParSalle: typesParSalle,
      typeEvenement: TypeEvenement.mariage,
    );

    expect(resultats.length, 1);
    expect(resultats.first.nom, 'Jardin des Fêtes');
  });

  test('Le filtre séminaire retourne la bonne salle', () {
    final resultats = filtrerSalles(
      salles: salles,
      recherche: '',
      typesParSalle: typesParSalle,
      typeEvenement: TypeEvenement.seminaire,
    );

    expect(resultats.length, 1);
    expect(resultats.first.ville, 'Namur');
  });

  test('La recherche et le filtre fonctionnent ensemble', () {
    final resultats = filtrerSalles(
      salles: salles,
      recherche: 'Liège',
      typesParSalle: typesParSalle,
      typeEvenement: TypeEvenement.mariage,
    );

    expect(resultats.length, 1);
    expect(resultats.first.id, '1');
  });

  test('Deux critères incompatibles donnent une liste vide', () {
    final resultats = filtrerSalles(
      salles: salles,
      recherche: 'Namur',
      typesParSalle: typesParSalle,
      typeEvenement: TypeEvenement.mariage,
    );

    expect(resultats, isEmpty);
  });

  test('Une salle sans type connu est exclue du filtre', () {
    final resultats = filtrerSalles(
      salles: salles,
      recherche: '',
      typesParSalle: const {},
      typeEvenement: TypeEvenement.mariage,
    );

    expect(resultats, isEmpty);
  });

  test('Le filtre ville retourne les salles de Liège', () {
    final resultats = filtrerSalles(
      salles: salles,
      recherche: '',
      typesParSalle: typesParSalle,
      ville: 'Liège',
    );

    expect(resultats.length, 1);
    expect(resultats.first.nom, 'Jardin des Fêtes');
  });

  test('Le filtre ville ignore les espaces et les majuscules', () {
    final resultats = filtrerSalles(
      salles: salles,
      recherche: '',
      typesParSalle: typesParSalle,
      ville: '  LIÈGE  ',
    );

    expect(resultats.length, 1);
    expect(resultats.first.ville, 'Liège');
  });

  test('Recherche, ville et événement fonctionnent ensemble', () {
    final resultats = filtrerSalles(
      salles: salles,
      recherche: 'jardin',
      typesParSalle: typesParSalle,
      ville: 'Liège',
      typeEvenement: TypeEvenement.mariage,
    );

    expect(resultats.length, 1);
    expect(resultats.first.id, '1');

    // Si on remplace Liège par Namur,
    // aucun résultat ne correspond aux trois critères.
    final aucunResultat = filtrerSalles(
      salles: salles,
      recherche: 'jardin',
      typesParSalle: typesParSalle,
      ville: 'Namur',
      typeEvenement: TypeEvenement.mariage,
    );

    expect(aucunResultat, isEmpty);
  });
}
