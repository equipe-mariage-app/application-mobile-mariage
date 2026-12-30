import '../domain/annonce_proprietaire.dart';

abstract interface class MesSallesRepository {
  Future<List<AnnonceProprietaire>> listerMesSalles();

  Future<void> enregistrerAnnonce(AnnonceProprietaire annonce);

  Future<String> nouvelIdentifiant();
}
