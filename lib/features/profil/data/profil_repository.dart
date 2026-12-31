import '../domain/profil_utilisateur.dart';

abstract class ProfilRepository {
  Future<ProfilUtilisateur> chargerProfil();

  Future<ProfilUtilisateur> enregistrerProfil(ProfilUtilisateur profil);
}
