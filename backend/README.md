# 🚀 Backend Idée - Générateur d'idées créatives

Ce backend fournit une API REST complète pour l'application mobile "Idée" - un générateur d'idées créatives.

## 📋 Table des matières

- [Fonctionnalités](#-fonctionnalités)
- [Architecture](#-architecture)
- [Installation](#-installation)
- [Configuration](#-configuration)
- [Utilisation](#-utilisation)
- [API Documentation](#-api-documentation)
- [Déploiement](#-déploiement)
- [Sécurité](#-sécurité)
- [Tests](#-tests)
- [Support](#-support)

## ✨ Fonctionnalités

### 🔐 Authentification & Utilisateurs
- **Inscription/Connexion** avec JWT
- **Gestion des profils** utilisateur
- **Rôles et permissions** (user, moderator, admin)
- **Vérification des comptes** par email
- **Réinitialisation de mot de passe**

### 💡 Gestion des Idées
- **CRUD complet** des idées créatives
- **Catégorisation** (business, créativité, technologie, etc.)
- **Filtrage avancé** (difficulté, budget, temps)
- **Recherche textuelle** et par tags
- **Système de notation** et commentaires

### ❤️ Favoris & Interactions
- **Gestion des favoris** par utilisateur
- **Système de likes** et partages
- **Historique des activités** utilisateur
- **Recommandations personnalisées**

### 📊 Analytics & Statistiques
- **Suivi des utilisages** et interactions
- **Métriques de performance** de l'application
- **Rapports d'utilisation** détaillés

### 🌍 Internationalisation
- **Support multi-langues** (FR, EN, ES)
- **Contenu localisé** par région
- **Préférences linguistiques** utilisateur

## 🏗️ Architecture

```
backend/
├── src/
│   ├── controllers/     # Contrôleurs de l'API
│   ├── models/         # Modèles de base de données
│   ├── routes/         # Définition des routes
│   ├── middleware/     # Middleware personnalisés
│   ├── services/       # Logique métier
│   ├── utils/          # Utilitaires et helpers
│   └── config/         # Configuration
├── docs/               # Documentation
├── tests/              # Tests unitaires et d'intégration
└── logs/               # Fichiers de logs
```

### Technologies utilisées
- **Node.js** - Runtime JavaScript
- **Express.js** - Framework web
- **PostgreSQL** - Base de données principale
- **Sequelize** - ORM pour la base de données
- **JWT** - Authentification stateless
- **Redis** - Cache et sessions
- **Joi** - Validation des données
- **Swagger** - Documentation de l'API

## 🛠️ Installation

### Prérequis
- Node.js 18+ 
- PostgreSQL 13+
- Redis 6+
- npm ou yarn

### Étapes d'installation

1. **Cloner le projet**
```bash
git clone <votre-repo>
cd backend
```

2. **Installer les dépendances**
```bash
npm install
```

3. **Configurer l'environnement**
```bash
cp env.example .env
# Éditer .env avec vos valeurs
```

4. **Configurer la base de données**
```bash
# Créer la base de données PostgreSQL
createdb idee_db

# Lancer les migrations
npm run migrate

# Remplir avec des données de test
npm run seed
```

5. **Démarrer le serveur**
```bash
# Mode développement
npm run dev

# Mode production
npm start
```

## ⚙️ Configuration

### Variables d'environnement

```bash
# Serveur
NODE_ENV=development
PORT=3000
API_VERSION=v1

# Base de données
DB_HOST=localhost
DB_PORT=5432
DB_NAME=idee_db
DB_USER=postgres
DB_PASSWORD=votre_mot_de_passe

# JWT
JWT_SECRET=votre_secret_tres_long_et_complexe
JWT_EXPIRES_IN=7d

# Redis
REDIS_HOST=localhost
REDIS_PORT=6379

# Email
SMTP_HOST=smtp.gmail.com
SMTP_USER=votre_email@gmail.com
SMTP_PASS=votre_mot_de_passe_app

# Sécurité
RATE_LIMIT_MAX_REQUESTS=100
RATE_LIMIT_WINDOW_MS=900000
```

### Configuration de la base de données

Le backend utilise PostgreSQL avec Sequelize comme ORM. Les modèles sont automatiquement synchronisés en mode développement.

## 🚀 Utilisation

### Démarrage rapide

```bash
# Installer les dépendances
npm install

# Configurer l'environnement
cp env.example .env
# Éditer .env

# Démarrer en mode développement
npm run dev
```

### Scripts disponibles

```bash
npm start          # Démarrer en production
npm run dev        # Démarrer en développement avec nodemon
npm test           # Lancer les tests
npm run migrate    # Exécuter les migrations
npm run seed       # Remplir la base avec des données de test
```

## 📚 API Documentation

### Endpoints principaux

#### Authentification
- `POST /api/auth/register` - Inscription
- `POST /api/auth/login` - Connexion
- `POST /api/auth/logout` - Déconnexion
- `GET /api/auth/verify` - Vérifier le token

#### Utilisateurs
- `GET /api/users/profile` - Profil utilisateur
- `PUT /api/users/profile` - Mettre à jour le profil
- `DELETE /api/users/profile` - Supprimer le compte

#### Idées
- `GET /api/ideas` - Lister les idées
- `POST /api/ideas` - Créer une idée
- `GET /api/ideas/:id` - Détails d'une idée
- `PUT /api/ideas/:id` - Modifier une idée
- `DELETE /api/ideas/:id` - Supprimer une idée

#### Recherche
- `GET /api/ideas/search` - Recherche avancée
- `GET /api/ideas/category/:category` - Idées par catégorie

#### Favoris
- `GET /api/favorites` - Favoris de l'utilisateur
- `POST /api/favorites/:id` - Ajouter aux favoris
- `DELETE /api/favorites/:id` - Retirer des favoris

### Exemples d'utilisation

#### Inscription d'un utilisateur
```bash
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "john_doe",
    "email": "john@example.com",
    "password": "SecurePass123!",
    "firstName": "John",
    "lastName": "Doe"
  }'
```

#### Connexion
```bash
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "john@example.com",
    "password": "SecurePass123!"
  }'
```

#### Créer une idée
```bash
curl -X POST http://localhost:3000/api/ideas \
  -H "Authorization: Bearer YOUR_JWT_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "title": "App de traduction d\'aboiements",
    "description": "Application qui traduit les aboiements de chiens en émotions humaines",
    "category": "technology",
    "difficulty": "Difficile",
    "budget": "Investissement"
  }'
```

## 🚀 Déploiement

### Déploiement en production

1. **Préparer l'environnement**
```bash
NODE_ENV=production
npm ci --only=production
```

2. **Configurer la base de données de production**
```bash
# Utiliser une base PostgreSQL hébergée
# Configurer les variables d'environnement
```

3. **Utiliser un process manager**
```bash
# PM2
npm install -g pm2
pm2 start src/server.js --name "idee-backend"

# Ou Docker
docker build -t idee-backend .
docker run -p 3000:3000 idee-backend
```

### Déploiement sur plateformes cloud

#### Heroku
```bash
heroku create idee-backend
heroku addons:create heroku-postgresql
heroku config:set NODE_ENV=production
git push heroku main
```

#### AWS
- Utiliser Elastic Beanstalk
- Configurer RDS pour PostgreSQL
- Utiliser ElastiCache pour Redis

#### Google Cloud
- Utiliser App Engine
- Configurer Cloud SQL
- Utiliser Memorystore pour Redis

## 🔒 Sécurité

### Mesures de sécurité implémentées

- **Helmet.js** - Headers de sécurité HTTP
- **CORS** - Contrôle d'accès cross-origin
- **Rate Limiting** - Protection contre les attaques DDoS
- **Validation des données** - Prévention des injections
- **JWT sécurisé** - Authentification stateless
- **Hash des mots de passe** - Protection des données sensibles
- **Middleware d'authentification** - Contrôle d'accès

### Bonnes pratiques

- Toujours utiliser HTTPS en production
- Changer régulièrement les secrets JWT
- Monitorer les tentatives de connexion
- Implémenter une liste noire de tokens
- Utiliser des variables d'environnement pour les secrets

## 🧪 Tests

### Lancer les tests

```bash
# Tests unitaires
npm test

# Tests avec couverture
npm run test:coverage

# Tests d'intégration
npm run test:integration
```

### Structure des tests

```
tests/
├── unit/           # Tests unitaires
├── integration/    # Tests d'intégration
├── fixtures/       # Données de test
└── mocks/          # Mocks et stubs
```

## 📱 Intégration avec l'App Store

### Préparation pour l'App Store

1. **Backend en production**
   - Déployer sur une plateforme cloud
   - Configurer un domaine personnalisé
   - Implémenter HTTPS obligatoire

2. **Configuration de l'app mobile**
   - Mettre à jour l'URL de l'API
   - Tester toutes les fonctionnalités
   - Vérifier la gestion des erreurs

3. **Tests de charge**
   - Simuler de nombreux utilisateurs
   - Vérifier les performances
   - Optimiser la base de données

### Métriques importantes

- **Temps de réponse** < 200ms
- **Disponibilité** > 99.9%
- **Taux d'erreur** < 0.1%
- **Concurrents** > 1000 utilisateurs

## 🆘 Support

### Documentation
- [Guide de démarrage rapide](docs/quickstart.md)
- [Guide de déploiement](docs/deployment.md)
- [Référence de l'API](docs/api-reference.md)

### Contact
- **Issues GitHub** - Pour les bugs et demandes de fonctionnalités
- **Email** - support@votre-app.com
- **Discord** - Communauté des développeurs

### Contribution
Les contributions sont les bienvenues ! Consultez le guide de contribution pour plus de détails.

---

**Développé avec ❤️ pour l'application Idée**

*Version 1.0.0 - Dernière mise à jour : Décembre 2024* 