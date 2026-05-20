# Script de lancement du Backend (`run-backend.bat`)

Ce fichier est un script de commande Windows (Batch) conçu pour automatiser le lancement du serveur backend Progressa et son exposition sécurisée sur Internet via un tunnel local.

## Fonctionnalités du script

### 1. Nettoyage des processus
Le script commence par arrêter toute instance existante de **PHP** (utilisée pour le backend) et de **Node.js** (utilisé par localtunnel). Cela garantit qu'il n'y a pas de conflit de port au démarrage de la nouvelle session.

### 2. Lancement du serveur Laravel
Il se déplace dans le dossier `progressa-be` et lance le serveur de développement :
```bash
php artisan serve --host=0.0.0.0 --port=8000
```
Le serveur est configuré pour écouter sur toutes les interfaces réseau (`0.0.0.0`), ce qui permet l'accès depuis d'autres appareils du réseau local (comme un téléphone physique en mode debug).

### 3. Exposition publique (LocalTunnel)
Pour permettre à l'application mobile (frontend) de communiquer avec le backend même en dehors du réseau local ou via des services Cloud (comme Firebase), le script utilise **LocalTunnel**.
- **URL Publique fixe** : `https://progressa-dev-2026.loca.lt`
- **Port exposé** : 8000
- **Sous-domaine** : Le sous-domaine est prédéfini pour éviter de changer l'adresse dans l'application à chaque redémarrage.

### 4. Automatisation et résilience
Le script inclut une boucle de surveillance (`:tunnel_loop`). Si LocalTunnel se déconnecte ou s'arrête de manière inattendue, le script attend 5 secondes et le relance automatiquement, garantissant ainsi que le backend reste joignable en permanence durant les sessions de développement.

## Comment l'utiliser ?

1. Assurez-vous d'avoir installé **PHP** (pour Laravel) et **Node.js** (pour npx/localtunnel).
2. Vérifiez que les dépendances du backend sont installées (`composer install`).
3. Double-cliquez sur `run-backend.bat` à la racine du projet.
4. Laissez la fenêtre de console ouverte tant que vous travaillez sur l'application.

> [!TIP]
> Si l'URL publique (`loca.lt`) est lente ou instable, vous pouvez utiliser l'adresse IP locale (ex: `http://192.168.1.15:8000`) directement dans les paramètres de l'application si votre appareil est sur le même réseau Wi-Fi.
