/// État du compte Sallio, distinct de la présence d’une session technique.
enum EtatCompte { profilIncomplet, actif }

class SessionSallio {
  const SessionSallio({required this.utilisateurId, required this.etatCompte});

  final String utilisateurId;
  final EtatCompte etatCompte;
}

abstract interface class SessionRepository {
  /// Émet l’état courant à l’abonnement et chaque changement de session.
  ///
  /// null indique un visiteur. Une lecture impossible est émise comme erreur
  /// du flux et ne doit pas être interprétée comme une déconnexion.
  Stream<SessionSallio?> observerSession();
}
