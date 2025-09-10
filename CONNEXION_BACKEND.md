# 🔗 Connexion Frontend-Backend

Ce guide explique comment connecter le frontend Flutter au backend Node.js et remplir la base de données PostgreSQL avec des données.

## 🚀 Démarrage rapide

### 1. Prérequis

- **Node.js** (version 18+)
- **PostgreSQL** (version 12+)
- **Flutter** (version 3.8.1+)
- **Dart** SDK

### 2. Configuration de la base de données

#### Installer PostgreSQL
```bash
# macOS avec Homebrew
brew install postgresql
brew services start postgresql

# Créer la base de données
createdb idee_db
```

#### Configurer les variables d'environnement
```bash
cd backend
cp env.example .env
```

Éditer le fichier `.env` :
```env
NODE_ENV=development
PORT=3000
API_VERSION=v1

# Base de données PostgreSQL
DB_HOST=localhost
DB_PORT=5432
DB_NAME=idee_db
DB_USER=votre_utilisateur
DB_PASSWORD=votre_mot_de_passe

# JWT
JWT_SECRET=votre_secret_jwt_tres_long_et_complexe
JWT_EXPIRES_IN=7d

# CORS
CORS_ORIGIN=http://localhost:3000,http://localhost:8080
```

### 3. Installation et démarrage du backend

```bash
cd backend

# Installer les dépendances
npm install

# Démarrer avec données (recommandé)
node start-with-data.js

# Ou démarrer normalement
npm run dev
```

Le serveur sera disponible sur `http://localhost:3000`

### 4. Installation et démarrage du frontend

```bash
# Dans le répertoire racine du projet
flutter pub get

# Démarrer l'application
flutter run
```

## 📊 Vérification de la connexion

### Test de l'API
```bash
cd backend
node test-api.js
```

### Test manuel
1. Ouvrir `http://localhost:3000` dans un navigateur
2. Vérifier que l'API répond avec les informations de base
3. Tester les endpoints :
   - `GET /api/categories` - Liste des catégories
   - `GET /api/ideas` - Liste des idées
   - `GET /api/ideas/random` - Idée aléatoire
   - `GET /api/favorites` - Favoris

## 🗄️ Structure de la base de données

### Tables créées

#### `categories`
- `id` - Clé primaire
- `name` - Nom unique (business, creativity, etc.)
- `displayName` - Nom d'affichage
- `icon` - Icône Material
- `color` - Couleur hexadécimale
- `description` - Description de la catégorie
- `isActive` - Statut actif
- `sortOrder` - Ordre d'affichage

#### `ideas`
- `id` - Clé primaire
- `title` - Titre de l'idée
- `description` - Description détaillée
- `category` - Catégorie (référence)
- `difficulty` - Difficulté (Facile/Moyen/Difficile)
- `budget` - Budget (Gratuit/Peu cher/Investissement)
- `isFavorite` - Statut favori
- `isPublic` - Visibilité publique
- `viewsCount` - Nombre de vues
- `likesCount` - Nombre de likes
- `tags` - Tags JSON
- `userId` - ID utilisateur (optionnel)

#### `users`
- `id` - Clé primaire
- `username` - Nom d'utilisateur unique
- `email` - Email unique
- `password` - Mot de passe hashé
- `firstName` - Prénom
- `lastName` - Nom
- `isActive` - Statut actif
- `isVerified` - Email vérifié
- `preferences` - Préférences JSON

## 🔧 Fonctionnalités API

### Endpoints disponibles

#### Catégories
- `GET /api/categories` - Liste des catégories
- `GET /api/categories/:id` - Catégorie par ID
- `POST /api/categories` - Créer une catégorie
- `PUT /api/categories/:id` - Modifier une catégorie
- `DELETE /api/categories/:id` - Supprimer une catégorie

#### Idées
- `GET /api/ideas` - Liste des idées (avec pagination)
- `GET /api/ideas/random` - Idée aléatoire
- `GET /api/ideas/search` - Recherche d'idées
- `GET /api/ideas/category/:category` - Idées par catégorie
- `GET /api/ideas/:id` - Idée par ID
- `POST /api/ideas` - Créer une idée
- `PUT /api/ideas/:id` - Modifier une idée
- `DELETE /api/ideas/:id` - Supprimer une idée
- `POST /api/ideas/:id/like` - Liker une idée

#### Favoris
- `GET /api/favorites` - Liste des favoris
- `POST /api/favorites/:id` - Ajouter aux favoris
- `DELETE /api/favorites/:id` - Retirer des favoris
- `POST /api/favorites/:id/toggle` - Basculer le statut

#### Analytics
- `GET /api/analytics/stats` - Statistiques générales
- `GET /api/analytics/categories` - Stats par catégorie
- `GET /api/analytics/difficulty` - Stats par difficulté
- `GET /api/analytics/budget` - Stats par budget
- `GET /api/analytics/trending` - Idées tendances

## 🎯 Données de test

Le script de seed crée :
- **10 catégories** avec icônes et couleurs
- **40+ idées** réparties dans toutes les catégories
- **1 utilisateur de test** (test@example.com / password123)

## 🔄 Mode hybride

L'application fonctionne en mode hybride :
1. **Priorité API** : Essaie d'abord de récupérer les données via l'API
2. **Fallback local** : En cas d'erreur, utilise les données locales
3. **Synchronisation** : Les favoris sont synchronisés entre API et stockage local

## 🐛 Dépannage

### Erreur de connexion à la base de données
```bash
# Vérifier que PostgreSQL est démarré
brew services list | grep postgresql

# Vérifier la connexion
psql -d idee_db -c "SELECT version();"
```

### Erreur CORS
Vérifier que `CORS_ORIGIN` dans `.env` inclut l'URL du frontend.

### Port déjà utilisé
```bash
# Changer le port dans .env
PORT=3001
```

### Données manquantes
```bash
# Relancer le seed
cd backend
node src/database/seed.js
```

## 📱 Test de l'application

1. **Démarrer le backend** : `node start-with-data.js`
2. **Démarrer le frontend** : `flutter run`
3. **Tester les fonctionnalités** :
   - Génération d'idées aléatoires
   - Filtrage par catégorie
   - Ajout/suppression de favoris
   - Recherche d'idées

## 🎉 Succès !

Si tout fonctionne, vous devriez voir :
- ✅ Backend démarré sur le port 3000
- ✅ Base de données remplie avec des données
- ✅ Frontend connecté à l'API
- ✅ Génération d'idées depuis la base de données
- ✅ Synchronisation des favoris

L'application est maintenant prête pour le développement et la production !
