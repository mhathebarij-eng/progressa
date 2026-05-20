# Progressa - Frontend (Flutter)

Ce projet est l'application mobile de la plateforme Progressa, développée avec **Flutter**. L'application utilise **Riverpod** pour la gestion d'état et suit une architecture modulaire et propre (Clean Architecture simplifiée) pour assurer la maintenabilité et la scalabilité.

## Architecture du Projet (`lib/`)

Le code source est organisé en trois piliers principaux : le cœur (`core`), les données (`data`) et les écrans (`pages`).

### `lib/core`
Ce dossier contient les éléments transversaux et les configurations fondamentales :
- **config**
    - `app_config.dart` : Configuration centrale (URLs API, paramètres globaux).
- **theme**
    - `app_theme.dart` : Définition des thèmes Material 3 (clair/sombre).
    - `theme_provider.dart` : Gestion du changement d'état du thème.
- **navigation**
    - `app_router.dart` : Configuration de GoRouter et gestion des accès aux pages.
- **network**
    - `api_client.dart` : Client HTTP (Dio) préconfiguré.
    - `cache_interceptor.dart` & `cache_helper.dart` : Gestion du cache réseau pour une meilleure réactivité.
- **storage**
    - `local_store.dart` : Gestion de la persistance locale des données.
- **services**
    - `notification_service.dart` : Gestion des notifications Push et Firebase.
- **utils**
    - `validators.dart` : Logique de validation des formulaires.
    - `toast_utils.dart` : Utilitaire pour les notifications visuelles (Toasts/SnackBars).
    - `name_parser.dart` : Aide au traitement et formatage des chaînes de caractères.
    - `app_logger.dart` : Outil de journalisation pour le débogage.
- **widgets**
    - Dossiers spécialisés : `academic`, `announcement`, `artelligence`, `attendance`, `exam`, `grade`, `home`, `message`, `timetable`, `user`.
    - `base` : Composants UI atomiques et réutilisables.
    - `qr_display_dialog.dart` : Composant dédié à l'affichage des QR Codes de connexion.

### `lib/data`
Gère la couche de données et l'interaction directe avec le backend :
- **models** : Classes de données (DTO) avec sérialisation JSON pour tous les objets métier (User, Exam, Attendance, etc.).
- **repositories** : Couche d'abstraction qui gère la logique de récupération des données et le lien avec les services.
- **providers** : Gestion de l'état réactif avec Riverpod (Business Logic). Gère le cycle de vie des données et l'interface utilisateur.
- **services** : Implémentation des appels API spécifiques pour chaque module de l'application.

### `lib/pages`
Contient l'interface utilisateur organisée par module fonctionnel :
- **auth** : Authentification complète (Login, Register, Reset Password, 2FA).
- **dashboard / home** : Tableaux de bord et écrans d'accueil par rôle (Etudiant, Parent, Professeur).
- **academic** : Suivi des périodes académiques et années scolaires.
- **attendance** : Système de suivi des présences et absences.
- **artelligence** : Services et outils basés sur l'intelligence artificielle.
- **exam / grade** : Calendriers d'examens et gestion des notes.
- **timetable** : Emplois du temps hebdomadaires dynamiques.
- **announcement** : Centre d'annonces et communiqués scolaires.
- **message** : Messagerie instantanée sécurisée entre les utilisateurs.
- **notification** : Gestion et historique des notifications Push.
- **profile / user** : Informations personnelles, gestion des comptes et préférences.
- **management** : Outils de gestion administrative pour les responsables.
- **class / subject / setting** : Configuration des classes, matières et paramètres de l'application.


### Fichiers de configuration et racines
- `main.dart` : Point d'entrée principal. Il initialise les services (Firebase, LocalStore), configure la localisation et lance l'application.
- `firebase_options.dart` : Configuration spécifique à la plateforme (Android/iOS) pour la connexion aux services Firebase.
- `firebase.json` : Configuration des services Firebase associés au projet (Cloud Messaging, etc.).
- `pubspec.yaml` : Fichier de gestion des dépendances (Riverpod, Dio, Firebase), des assets (images, icônes) et des polices de caractères du projet.


---

## Commandes Mobiles Utiles

### Installation des dépendances
```bash
flutter pub get
```

### Lancement de l'application (Développement)
```bash
flutter run
```

### Génération de code (si utilisation de JSON Serializable ou Riverpod Generator)
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```
