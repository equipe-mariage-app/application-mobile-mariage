// Remplit les émulateurs Firebase avec des données de démonstration.
//
// Prérequis : `firebase emulators:start` tourne dans un autre terminal.
// Lancement : dart run firebase/seed_demo.dart
//
// Les mots de passe ci-dessous sont factices : ils n'existent que dans
// les émulateurs locaux (projet demo-sallio), jamais sur un vrai Firebase.
import 'dart:convert';
import 'dart:io';

const projet = 'demo-sallio';
const authHote = 'http://127.0.0.1:9099';
const firestoreHote = 'http://127.0.0.1:8180';
const motDePasseDemo = 'demo1234';

// --- Les données de démonstration -----------------------------------------

const proprietaires = [
  (id: 'proprio-liege', email: 'proprio.liege@sallio.test', nom: 'Propriétaire Liège'),
  (id: 'proprio-namur', email: 'proprio.namur@sallio.test', nom: 'Propriétaire Namur'),
];

const salles = <String, Map<String, Object>>{
  'salle-jardin-fetes': {
    'nom': 'Le Jardin des Fêtes',
    'ville': 'Liège',
    'description': 'Grande salle avec jardin, idéale pour les mariages.',
    'capacite': 120,
    'prixJournalierEnCentimes': 95000,
    'proprietaireId': 'proprio-liege',
    'publiee': true,
  },
  'salle-grange-ourthe': {
    'nom': "La Grange de l'Ourthe",
    'ville': 'Esneux',
    'description': 'Ancienne grange rénovée au bord de la rivière.',
    'capacite': 80,
    'prixJournalierEnCentimes': 70000,
    'proprietaireId': 'proprio-liege',
    'publiee': true,
  },
  'salle-atelier-evenements': {
    'nom': "L'Atelier des Événements",
    'ville': 'Namur',
    'description': 'Espace moderne pour fêtes et anniversaires.',
    'capacite': 40,
    'prixJournalierEnCentimes': 45000,
    'proprietaireId': 'proprio-namur',
    'publiee': true,
  },
  'salle-loft-brouillon': {
    'nom': 'Le Loft (brouillon)',
    'ville': 'Namur',
    'description': 'Salle pas encore publiée : ne doit pas apparaître au catalogue.',
    'capacite': 60,
    'prixJournalierEnCentimes': 60000,
    'proprietaireId': 'proprio-namur',
    'publiee': false,
  },
};

// --- Le programme -----------------------------------------------------------

final _client = HttpClient();

Future<void> main() async {
  try {
    stdout.writeln('1/3 Vidage des émulateurs...');
    await _requete('DELETE', '$authHote/emulator/v1/projects/$projet/accounts');
    await _requete(
      'DELETE',
      '$firestoreHote/emulator/v1/projects/$projet/databases/(default)/documents',
    );

    stdout.writeln('2/3 Création des propriétaires...');
    for (final p in proprietaires) {
      await _requete(
        'POST',
        '$authHote/identitytoolkit.googleapis.com/v1/projects/$projet/accounts',
        corps: {
          'localId': p.id,
          'email': p.email,
          'password': motDePasseDemo,
          'displayName': p.nom,
        },
      );
      await _ecrireDocument('utilisateurs/${p.id}', {
        'nom': p.nom,
        'etatCompte': 'actif',
      });
    }

    stdout.writeln('3/3 Création des salles...');
    for (final salle in salles.entries) {
      await _ecrireDocument('salles/${salle.key}', salle.value);
    }

    stdout.writeln(
      'Terminé : ${proprietaires.length} propriétaires et ${salles.length} salles. '
          'Voir http://127.0.0.1:4000',
    );
  } on SocketException {
    stderr.writeln(
      'Impossible de joindre les émulateurs. '
          "Lancez d'abord : firebase emulators:start",
    );
    exitCode = 1;
  } on HttpException catch (erreur) {
    stderr.writeln('Erreur : ${erreur.message}');
    exitCode = 1;
  } finally {
    _client.close();
  }
}

/// Écrit un document Firestore (le crée ou le remplace).
Future<void> _ecrireDocument(String chemin, Map<String, Object> champs) {
  return _requete(
    'PATCH',
    '$firestoreHote/v1/projects/$projet/databases/(default)/documents/$chemin',
    corps: {
      'fields': {
        for (final champ in champs.entries) champ.key: _versFirestore(champ.value),
      },
    },
  );
}

/// Firestore veut le type de chaque valeur : {"stringValue": "Liège"}, etc.
Map<String, Object> _versFirestore(Object valeur) => switch (valeur) {
  String texte => {'stringValue': texte},
  bool oui => {'booleanValue': oui},
  int nombre => {'integerValue': '$nombre'},
  _ => throw ArgumentError('Type non géré : $valeur'),
};

/// Envoie une requête HTTP aux émulateurs, en mode administrateur.
Future<void> _requete(String methode, String url, {Map<String, Object>? corps}) async {
  final requete = await _client.openUrl(methode, Uri.parse(url));
  // « Bearer owner » = passe administrateur, accepté UNIQUEMENT par les émulateurs.
  requete.headers.set(HttpHeaders.authorizationHeader, 'Bearer owner');
  if (corps != null) {
    requete.headers.contentType = ContentType.json;
    requete.add(utf8.encode(jsonEncode(corps)));
  }
  final reponse = await requete.close();
  final texte = await reponse.transform(utf8.decoder).join();
  if (reponse.statusCode >= 300) {
    throw HttpException('$methode $url -> ${reponse.statusCode} : $texte');
  }
}