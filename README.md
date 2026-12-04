# Sallio

Sallio est une application Flutter de recherche et de réservation de salles événementielles. Le SDK commun de l’équipe est **Flutter 3.47.6 stable avec Dart 3.13.5**.

## Cloner le dépôt

```bash
git clone https://github.com/equipe-mariage-app/application-mobile-mariage.git
cd application-mobile-mariage
```

## Android Studio ou IntelliJ IDEA avec le SDK local

1. Installer [Flutter 3.47.6](https://docs.flutter.dev/install/archive) et les plugins Flutter et Dart dans Android Studio ou IntelliJ IDEA. Utiliser Android Studio pour installer le SDK Android et gérer les émulateurs.
2. Ouvrir la racine du projet, qui contient `pubspec.yaml`. Dans **Settings → Languages & Frameworks → Flutter**, sélectionner le dossier du SDK Flutter 3.47.6. Ajouter son dossier `bin` au PATH pour utiliser les commandes ci-dessous.
3. Dans **Tools → SDK Manager**, installer Android SDK Platform **API 36**, Android SDK Command-line Tools et **NDK (Side by side) 28.2.13676358**. Vérifier l’environnement et les licences avec `flutter doctor -v`.
4. Dans **Tools → Device Manager**, démarrer un émulateur ou connecter un téléphone Android. Sélectionner l’appareil puis lancer `lib/main.dart` avec **Run**.

Depuis la racine du projet, vérifier le SDK et le code :

```bash
flutter --version
flutter pub get
flutter analyze --no-pub
flutter test --no-pub
```

## VS Code avec Dev Containers

1. Installer Docker avec Compose, VS Code et l’extension **Dev Containers**.
2. Démarrer Docker, ouvrir la racine du dépôt dans VS Code et choisir **Dev Containers: Reopen in Container**. Si le conteneur existait avant le changement d’image, choisir **Dev Containers: Rebuild Container**.
3. Dans le terminal du conteneur, lancer les mêmes commandes Flutter que ci-dessus. Docker Compose construit `sallio-flutter:3.47.6` à partir de `.devcontainer/Dockerfile`. Le Dockerfile fixe l’image de base par son digest et installe Flutter 3.47.6.

Pour reconstruire depuis un terminal hôte, lancez `docker compose build flutter-workspace`. Pour vérifier ensuite, exécuter toutes les étapes dans le même conteneur afin qu’elles utilisent le même cache de dépendances :

```bash
docker compose run --rm flutter-workspace sh -c 'flutter --version && flutter pub get && flutter analyze --no-pub && flutter test --no-pub'
```

Après un passage entre le SDK local et le conteneur, relancer `flutter pub get` dans l’environnement utilisé pour régénérer les chemins de dépendances.

Pour un aperçu Web, démarrer le service avec `docker compose up -d flutter-workspace`, puis lancer :

```bash
docker compose exec flutter-workspace flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8080
```

Ouvrir [localhost:8080](http://localhost:8080). Pour arrêter le service, utiliser `docker compose stop flutter-workspace`.

## Contribuer

Créer une branche de travail depuis `develop` à jour. Pousser cette branche et ouvrir une pull request vers `develop` en indiquant la référence du ticket et les vérifications effectuées. Demander une revue à un membre de l’équipe avant la fusion. [Guide de contribution](https://github.com/equipe-mariage-app/application-mobile-mariage/wiki/Contribuer)
