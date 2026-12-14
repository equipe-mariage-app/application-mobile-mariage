/// Informations publiques d’une salle publiée dans le catalogue.
class Salle {
  const Salle({
    required this.id,
    required this.nom,
    required this.ville,
    required this.description,
    required this.capacite,
    required this.prixJournalierEnCentimes,
  });

  final String id;
  final String nom;
  final String ville;
  final String description;
  final int capacite;

  /// Prix journalier en centimes d’euro, sans calcul en virgule flottante.
  final int prixJournalierEnCentimes;
}
