import '../domain/profil_utilisateur.dart';
import 'profil_repository.dart';

class FauxProfilRepository implements ProfilRepository {
  ProfilUtilisateur _profil = const ProfilUtilisateur(
    id: 'demo-user',
    prenom: 'Marcin',
    nom: 'Tznadel',
    email: '',
    estProprietaire: false,
  );

  @override
  Future<ProfilUtilisateur> chargerProfil() async {
    return _profil;
  }

  @override
  Future<ProfilUtilisateur> enregistrerProfil(ProfilUtilisateur profil) async {
    if (profil.id != _profil.id) {
      throw StateError('Profil de démonstration introuvable.');
    }

    _profil = profil;
    return _profil;
  }
}
