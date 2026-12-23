import '../domain/catalogue_repository.dart';
import '../domain/salle.dart';

class FauxCatalogueRepository implements CatalogueRepository {
  FauxCatalogueRepository({Iterable<Salle> salles = sallesDeDemonstration})
    : _sallesParId = {for (final salle in salles) salle.id: salle};

  final Map<String, Salle> _sallesParId;

  @override
  Future<List<Salle>> listerSallesPubliees() async =>
      List<Salle>.unmodifiable(_sallesParId.values);

  @override
  Future<Salle?> trouverSallePubliee(String id) async => _sallesParId[id];

  static const sallesDeDemonstration = [
    Salle(
      id: 'salle-demo-1',
      nom: 'Le Jardin des Fêtes',
      ville: 'Liège',
      description: 'Une salle lumineuse avec un jardin pour les réceptions.',
      capacite: 120,
      prixJournalierEnCentimes: 95000,
    ),
    Salle(
      id: 'salle-demo-2',
      nom: 'L’Atelier des Événements',
      ville: 'Namur',
      description: 'Un espace modulable pour les petits événements.',
      capacite: 40,
      prixJournalierEnCentimes: 45000,
    ),

    // Nouvelle salle à Liège.
    Salle(
      id: 'salle-demo-3',
      nom: 'La Verrière Liégeoise',
      ville: 'Liège',
      description: 'Une salle moderne pour anniversaires et séminaires.',
      capacite: 80,
      prixJournalierEnCentimes: 75000,
    ),

    // Nouvelle salle à Bruxelles.
    Salle(
      id: 'salle-demo-4',
      nom: 'Le Loft de Bruxelles',
      ville: 'Bruxelles',
      description:
          'Un grand espace pour mariages et événements professionnels.',
      capacite: 150,
      prixJournalierEnCentimes: 120000,
    ),
  ];
}
