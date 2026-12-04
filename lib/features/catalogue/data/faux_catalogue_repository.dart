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
  ];
}
