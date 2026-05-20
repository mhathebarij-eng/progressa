# Progressa - Backend (Laravel)

Ce projet constitue le backend de l'application Progressa, construit avec le framework **Laravel**. Il fournit l'API nécessaire au fonctionnement de la plateforme.

## Installation et Base de données

Pour configurer et initialiser la base de données, utilisez les commandes suivantes :

### 1. Migrer la base de données
Crée la structure des tables :
```bash
php artisan migrate
```

### 2. Remplir la base de données (Seeding)
Ajoute les données initiales et de test :
```bash
php artisan db:seed
```

### 3. Réinitialisation complète (Optionnel)
Supprime toutes les tables, les recrée et lance le seeding :
```bash
php artisan migrate:fresh --seed
```

## Architecture du Projet


Voici une explication du rôle des principaux dossiers et fichiers du projet :

### `app/Http`
Ce dossier est le cœur de la gestion des requêtes web. Il contient :
- **Controllers** : Les contrôleurs qui traitent la logique de navigation et les interactions entre les modèles et les vues (ou réponses API).
    - `AuthController` : Authentification (connexion, déconnexion).
    - `UserController` : Gestion des profils et utilisateurs.
    - `AcademicPeriodController` : Gestion des périodes scolaires.
    - `SchoolController` : Informations sur l'établissement.
    - `ClassController` : Gestion des classes.
    - `SubjectController` : Gestion des matières.
    - `EnrollmentController` : Inscriptions des élèves.
    - `AttendanceController` : Suivi des présences.
    - `TimetableController` : Gestion des emplois du temps.
    - `ExamController` : Organisation des examens.
    - `GradeController` : Gestion des notes.
    - `AnnouncementController` : Annonces et communiqués.
    - `MessageController` : Messagerie interne.
    - `NotificationController` : Historique des notifications.
    - `FcmTokenController` : Jetons Firebase pour notifications Push.
    - `LocalAdminController` : Administration locale des données.
    - `Controller` : Contrôleur de base du framework.
- **Middleware** : Les filtres habituels pour vérifier les requêtes entrantes (par exemple, l'authentification).
    - `RoleMiddleware` : Vérifie si l'utilisateur possède le rôle nécessaire pour accéder à une route.

### `app/Mail`
Contient toutes les classes relatives à l'envoi d'e-mails. Chaque classe représente un type d'e-mail spécifique (Mailable) et définit sa structure et ses données.
- `AttendanceAlertMail` : Alerte d'absence ou de retard envoyée aux parents.
- `GradePostedMail` : Notification de publication d'une nouvelle note.
- `MonthlySummaryMail` : Résumé mensuel d'activité et de performance.
- `PasswordResetCodeMail` : Envoi du code pour la récupération de mot de passe.
- `TwoFactorCodeMail` : Code de vérification pour la double authentification.
- `WelcomeEmail` : E-mail de bienvenue après inscription.


### `app/Models`
Regroupe les modèles Eloquent de l'application, représentant les tables de la base de données :
- `User` : Utilisateurs du système (identifiants, authentification).
- `Role` : Définition des rôles (Admin, Professeur, Elève, Parent).
- `StudentProfile` / `TeacherProfile` / `ParentProfile` : Profils détaillés selon le type d'utilisateur.
- `School` : Informations sur l'établissement scolaire.
- `SchoolClass` : Gestion des classes de l'école.
- `Subject` : Matières enseignées dans l'établissement.
- `AcademicYear` / `AcademicTerm` : Gestion des années scolaires et des trimestres/semestres.
- `Enrollment` : Inscription des élèves aux classes et matières.
- `Attendance` : Registre des présences et absences.
- `Timetable` : Gestion des emplois du temps.
- `Exam` : Définition des épreuves et examens.
- `Grade` : Notes et évaluations des élèves.
- `Holiday` : Calendrier des vacances et jours fériés.
- `Announcement` : Annonces et communications de l'établissement.
- `Conversation` / `Message` : Système de messagerie interne.
- `Notification` : Historique des notifications envoyées.
- `FcmToken` : Stockage des jetons Firebase pour les notifications push.
- `QrLoginToken` : Jetons pour l'authentification sécurisée par QR Code.


### `app/Observers`
Contient les "Observers" (observateurs) qui écoutent les événements de cycle de vie des modèles pour automatiser des actions :
- `AnnouncementObserver` : Notification automatique lors de la publication d'annonces.
- `AttendanceObserver` : Envoi d'alertes immédiates lors du marquage d'absences ou de retards.
- `ExamObserver` : Alertes et planification liées à la création d'examens.
- `GradeObserver` : Notification des parents/élèves lors de la saisie d'une nouvelle note.
- `HolidayObserver` : Gestion des conséquences sur le calendrier lors de l'ajout de jours fériés.
- `TimetableObserver` : Notification lors de changements dans l'emploi du temps.


### `app/Providers`
Contient les fournisseurs de services (Service Providers) responsables de la configuration de l'application :
- `AppServiceProvider` : Enregistrement des services, configurations globales et configurations des composants tiers.


### `app/Services`
Contient la logique métier (Business Logic) complexe découplée des contrôleurs :
- `FcmService` : Logique d'envoi des notifications Push via Firebase Cloud Messaging.


### `app/Traits`
Regroupe les "Traits" PHP pour la réutilisation de code :
- `AcademicScoping` : Permet de filtrer automatiquement les résultats des requêtes en fonction du contexte académique (ex: année scolaire actuelle).


### `database`
Contient tout ce qui concerne la structure et l'initialisation de la base de données :

- **Migrations** : Historique des modifications de la structure de la base de données.
    - **Authentification & Système** : `Roles`, `Users`, `Cache`, `Jobs`, `Personal Access Tokens`, `Password Reset Codes`, `Two Factor Codes`, `QR Login Tokens`, `FCM Tokens`.
    - **Structure Académique** : `Academic Years`, `Academic Terms`, `School Classes`, `Subjects`.
    - **Profils Utilisateurs** : `Student Profiles`, `Teacher Profiles`, `Parent Profiles`.
    - **Inscriptions & Relations** : `Enrollments`, `Parent-Student` (pivot), `Subject-Teacher` (pivot).
    - **Suivi Pédagogique** : `Exams`, `Attendance`, `Grades`, `Timetables`, `Holidays`.
    - **Communication** : `Announcements`, `Conversations`, `Messages`, `Notifications`.

- **Seeders** : Scripts pour remplir la base de données avec des données initiales ou de test.
    - `DatabaseSeeder` : Lanceur principal de tous les seeders.
    - `RoleSeeder` & `UserSeeder` : Création des rôles de base et des comptes utilisateurs.
    - `ClassSeeder`, `SubjectSeeder`, `AcademicPeriodSeeder` : Initialisation de l'organisation scolaire.
    - `TimetableSeeder`, `ExamSeeder`, `GradeSeeder`, `AttendanceSeeder` : Données de test pour les cours, notes et présences.
    - `AnnouncementSeeder`, `MessageSeeder`, `NotificationSeeder` : Simulation de contenus de communication.

- **Factories** : Modèles de génération de données factices pour les tests.


### `resources`
Ce dossier contient les ressources "sources" de l'application :
- **Views** : Contient les templates Blade utilisés pour générer le HTML :
    - `emails` : Modèles pour les e-mails envoyés (auth, absences, notes, bienvenue).
    - `local-admins` : Interface simple pour la gestion locale des administrateurs.
- **CSS & JS** : Contient les fichiers de styles et de scripts non compilés.


### `.env`
Fichier de configuration des variables d'environnement. Il contient les paramètres spécifiques à l'installation locale, comme les accès à la base de données, les clés d'API et les configurations de messagerie.

---
