import 'salle.dart';

/// Filtre les salles à partir d'un mot-clé.
List<Salle> rechercherSalles(List<Salle> salles, String recherche) {
  // Ignore les espaces et les majuscules.
  final motCle = recherche.trim().toLowerCase();

  // Sans recherche, on retourne toutes les salles.
  if (motCle.isEmpty) {
    return List<Salle>.from(salles);
  }

  // On recherche dans le nom, la ville et la description.
  return salles.where((salle) {
    final nom = salle.nom.toLowerCase();
    final ville = salle.ville.toLowerCase();
    final description = salle.description.toLowerCase();

    return nom.contains(motCle) ||
        ville.contains(motCle) ||
        description.contains(motCle);
  }).toList();
}
