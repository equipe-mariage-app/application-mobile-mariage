import 'salle.dart';
import 'recherche_salles.dart';

enum TypeEvenement { mariage, anniversaire, seminaire }

/// Combine les filtres du catalogue Sallio.
List<Salle> filtrerSalles({
  required List<Salle> salles,
  required String recherche,
  required Map<String, Set<TypeEvenement>> typesParSalle,
  TypeEvenement? typeEvenement,
  String? ville,
}) {
  // 1. Recherche par mot-clé.
  final resultatsRecherche = rechercherSalles(salles, recherche);

  // 2. Prépare le filtre de ville.
  final villeRecherchee = ville?.trim().toLowerCase();

  // 3. Combine les trois critères.
  return resultatsRecherche.where((salle) {
    final correspondAuType =
        typeEvenement == null ||
        (typesParSalle[salle.id]?.contains(typeEvenement) ?? false);

    final correspondAVille =
        villeRecherchee == null ||
        villeRecherchee.isEmpty ||
        salle.ville.trim().toLowerCase() == villeRecherchee;

    return correspondAuType && correspondAVille;
  }).toList();
}
