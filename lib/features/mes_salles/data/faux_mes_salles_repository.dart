import '../domain/annonce_proprietaire.dart';
import '../domain/mes_salles_repository.dart';

/// Stockage temporaire en mémoire pour l'issue #46.
///
/// Les données seront remplacées par une source
/// persistante lorsque l'issue #39 sera intégrée.
class FauxMesSallesRepository implements MesSallesRepository {
  final Map<String, AnnonceProprietaire> _annonces = {};
  int _prochainId = 1;

  @override
  Future<List<AnnonceProprietaire>> listerMesSalles() async {
    return List<AnnonceProprietaire>.unmodifiable(_annonces.values);
  }

  @override
  Future<String> nouvelIdentifiant() async {
    final identifiant = 'annonce-demo-${_prochainId++}';
    return identifiant;
  }

  @override
  Future<void> enregistrerAnnonce(AnnonceProprietaire annonce) async {
    _annonces[annonce.salle.id] = annonce;
  }
}
