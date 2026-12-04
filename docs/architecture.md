# Décision d’architecture — MVVM avec Riverpod

**Statut** · Proposée pour revue dans le cadre du ticket [#2](https://github.com/equipe-mariage-app/application-mobile-mariage/issues/2).

## Contexte et décision

Le catalogue doit s’ouvrir sans compte. L’équipe frontend doit pouvoir construire les écrans avant que les requêtes Firebase soient disponibles. La gestion des salles et la réservation ajoutent ensuite des règles de session et d’autorisation qui doivent pouvoir être testées séparément.

Organiser le code **par fonctionnalité** et appliquer **MVVM** à la présentation. Le ViewModel produit l’état de l’écran et reçoit les actions de la vue. **Riverpod** fournit les dépendances, gère l’observation des états et permet de remplacer un fournisseur pendant un test. Les widgets Flutter restent responsables du rendu et des interactions. Les modèles et contrats métier sont écrits en Dart et peuvent être utilisés sans Flutter ni Firebase.

Un état conservé uniquement dans les widgets convient à une interaction locale, comme l’ouverture d’un panneau de filtres. Un ViewModel convient au catalogue, dont la lecture asynchrone, le réessai et les états doivent être vérifiés ensemble. Les cas d’usage sont ajoutés quand une règle est complexe ou partagée, par exemple pour une transition de réservation.

## Responsabilités et dépendances

| Élément | Responsabilité | Exemple dans Sallio |
| --- | --- | --- |
| Vue | Afficher l’état et transmettre les actions au ViewModel. | Afficher une liste, un état vide, un chargement ou une erreur avec « Réessayer ». |
| ViewModel | Transformer les résultats métier en états d’écran et coordonner les actions. | Demander les salles publiées et produire le nouvel état après une relance. |
| Repository | Définir les opérations métier accessibles à la présentation et fournir leur implémentation. | Le contrat du catalogue renvoie des salles et des erreurs métier. Une implémentation utilise des données fictives, une autre utilise Firebase. |
| Service | Encapsuler l’accès à une source ou à un SDK externe. | Un service Firestore lit les annonces. Le repository convertit le résultat et les erreurs vers les types utilisés dans l’application. |
| Cas d’usage | Porter une règle qui dépasse la préparation d’un écran. | Encadrer une transition de réservation. La confirmation et les autorisations restent vérifiées côté serveur. |
| Fournisseurs Riverpod | Assembler les implémentations au point d’entrée et permettre leur substitution. | Un test injecte un repository fictif puis observe les états du ViewModel. |

```mermaid
flowchart LR
    V["Vue Flutter"] --> VM["ViewModel Riverpod"]
    VM --> R["Contrat Dart du repository"]
    VM --> U["Cas d’usage si nécessaire"]
    U --> R
    F["Repository fictif"] -. implémente .-> R
    RF["Repository Firebase"] -. implémente .-> R
    RF --> S["Service FlutterFire"]
```

Le contrat appartient au domaine de la fonctionnalité. La présentation dépend de ce contrat. La couche données l’implémente. Le choix de l’implémentation se fait au point de composition de l’application via les fournisseurs Riverpod. Ainsi, remplacer les données fictives par Firebase ne demande aucune modification des widgets du catalogue.

## Frontières des fonctionnalités

| Fonctionnalité | Périmètre |
| --- | --- |
| Catalogue | Liste publique, recherche et fiche de salle. Le visiteur peut consulter les annonces et les disponibilités déclarées sans compte. |
| Compte | Inscription, connexion, déconnexion et état du compte Sallio. Expose l’état de session aux fonctionnalités qui en ont besoin. |
| Propriétaire | Publication, édition et disponibilités des salles depuis l’application mobile. L’accès dépend de la session et des droits sur la salle. |
| Réservation | Demande, résultat et historique du client. L’action garde l’identifiant de la salle pour reprendre après authentification. Le mode de confirmation reste cadré dans le ticket [#30](https://github.com/equipe-mariage-app/application-mobile-mariage/issues/30). |

## Arborescence cible

```text
lib/
  main.dart
  app/                      # Démarrage, navigation et composition
  features/
    catalogue/
      presentation/         # Vue, état et ViewModel
      domain/               # Modèles et contrats Dart
      data/                 # Repositories et services du catalogue
    compte/
    proprietaire/
    reservation/
test/
  features/
    catalogue/              # Tests d’état et de widget selon le scénario
```

Créer les dossiers au fur et à mesure des premiers fichiers. Coordonner le thème et les composants visuels communs avec le ticket [#28](https://github.com/equipe-mariage-app/application-mobile-mariage/issues/28).

## Mise en œuvre et validation

1. **[#25](https://github.com/equipe-mariage-app/application-mobile-mariage/issues/25)** · Ajouter les points d’entrée et les fournisseurs. Vérifier que le catalogue est accessible sans compte et qu’un test peut substituer un fournisseur sans initialiser Firebase.
2. **[#26](https://github.com/equipe-mariage-app/application-mobile-mariage/issues/26)** · Valider les contrats de salles, de session et de réservation avec le frontend et le backend. Convenir des formats de jours, des erreurs métier et des données fictives.
3. **[#27](https://github.com/equipe-mariage-app/application-mobile-mariage/issues/27)** · Brancher une première vue sur un ViewModel et un repository fictif. Tester le chargement, la liste vide, le résultat et l’erreur. Démontrer que le repository peut être remplacé au niveau du fournisseur.
