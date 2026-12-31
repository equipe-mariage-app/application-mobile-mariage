class ProfilUtilisateur {
  const ProfilUtilisateur({
    required this.id,
    required this.prenom,
    required this.nom,
    required this.email,
    required this.estProprietaire,
  });

  final String id;
  final String prenom;
  final String nom;
  final String email;
  final bool estProprietaire;

  String get nomComplet => '$prenom $nom'.trim();

  String get initiale =>
      prenom.trim().isEmpty ? '?' : prenom.trim()[0].toUpperCase();

  ProfilUtilisateur copyWith({
    String? prenom,
    String? nom,
    String? email,
    bool? estProprietaire,
  }) {
    return ProfilUtilisateur(
      id: id,
      prenom: prenom ?? this.prenom,
      nom: nom ?? this.nom,
      email: email ?? this.email,
      estProprietaire: estProprietaire ?? this.estProprietaire,
    );
  }
}
