import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/faux_profil_repository.dart';
import '../domain/profil_repository.dart';
import '../domain/profil_utilisateur.dart';

final profilRepositoryProvider = Provider<ProfilRepository>(
  (ref) => FauxProfilRepository(),
);

final profilUtilisateurProvider = FutureProvider<ProfilUtilisateur>((ref) {
  final repository = ref.watch(profilRepositoryProvider);
  return repository.chargerProfil();
});
