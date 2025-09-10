#!/bin/bash

# 🚀 Script d'installation automatique pour le Backend Idée
# Ce script configure automatiquement votre environnement de développement

set -e  # Arrêter en cas d'erreur

echo "🚀 Installation du Backend Idée - Générateur d'idées créatives"
echo "================================================================"
echo ""

# Couleurs pour les messages
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Fonction pour afficher les messages colorés
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Vérifier les prérequis
print_status "Vérification des prérequis..."

# Vérifier Node.js
if ! command -v node &> /dev/null; then
    print_error "Node.js n'est pas installé. Veuillez l'installer depuis https://nodejs.org/"
    exit 1
fi

NODE_VERSION=$(node --version | cut -d'v' -f2 | cut -d'.' -f1)
if [ "$NODE_VERSION" -lt 18 ]; then
    print_error "Node.js 18+ est requis. Version actuelle: $(node --version)"
    exit 1
fi

print_success "Node.js $(node --version) détecté"

# Vérifier npm
if ! command -v npm &> /dev/null; then
    print_error "npm n'est pas installé"
    exit 1
fi

print_success "npm $(npm --version) détecté"

# Vérifier PostgreSQL
if ! command -v psql &> /dev/null; then
    print_warning "PostgreSQL n'est pas installé. Veuillez l'installer manuellement."
    print_status "Instructions: https://www.postgresql.org/download/"
else
    print_success "PostgreSQL détecté"
fi

# Vérifier Redis
if ! command -v redis-server &> /dev/null; then
    print_warning "Redis n'est pas installé. Veuillez l'installer manuellement."
    print_status "Instructions: https://redis.io/download"
else
    print_success "Redis détecté"
fi

echo ""

# Installation des dépendances
print_status "Installation des dépendances npm..."
npm install

if [ $? -eq 0 ]; then
    print_success "Dépendances installées avec succès"
else
    print_error "Erreur lors de l'installation des dépendances"
    exit 1
fi

echo ""

# Configuration de l'environnement
print_status "Configuration de l'environnement..."

if [ ! -f .env ]; then
    if [ -f env.example ]; then
        cp env.example .env
        print_success "Fichier .env créé à partir de env.example"
        print_warning "Veuillez éditer le fichier .env avec vos valeurs"
    else
        print_error "Fichier env.example introuvable"
        exit 1
    fi
else
    print_warning "Fichier .env existe déjà"
fi

echo ""

# Création des dossiers nécessaires
print_status "Création des dossiers nécessaires..."
mkdir -p logs
mkdir -p uploads
mkdir -p temp

print_success "Dossiers créés"

echo ""

# Configuration de la base de données
print_status "Configuration de la base de données..."

# Demander les informations de la base de données
read -p "Voulez-vous configurer la base de données maintenant ? (y/n): " -n 1 -r
echo

if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo ""
    print_status "Configuration de la base de données PostgreSQL"
    echo "------------------------------------------------"
    
    read -p "Nom d'utilisateur PostgreSQL (défaut: postgres): " DB_USER
    DB_USER=${DB_USER:-postgres}
    
    read -s -p "Mot de passe PostgreSQL: " DB_PASSWORD
    echo
    
    read -p "Hôte PostgreSQL (défaut: localhost): " DB_HOST
    DB_HOST=${DB_HOST:-localhost}
    
    read -p "Port PostgreSQL (défaut: 5432): " DB_PORT
    DB_PORT=${DB_PORT:-5432}
    
    read -p "Nom de la base de données (défaut: idee_db): " DB_NAME
    DB_NAME=${DB_NAME:-idee_db}
    
    # Mettre à jour le fichier .env
    if [ -f .env ]; then
        sed -i.bak "s/DB_USER=.*/DB_USER=$DB_USER/" .env
        sed -i.bak "s/DB_PASSWORD=.*/DB_PASSWORD=$DB_PASSWORD/" .env
        sed -i.bak "s/DB_HOST=.*/DB_HOST=$DB_HOST/" .env
        sed -i.bak "s/DB_PORT=.*/DB_PORT=$DB_PORT/" .env
        sed -i.bak "s/DB_NAME=.*/DB_NAME=$DB_NAME/" .env
        
        print_success "Fichier .env mis à jour avec les informations de la base de données"
        
        # Essayer de créer la base de données
        print_status "Tentative de création de la base de données..."
        if PGPASSWORD=$DB_PASSWORD psql -h $DB_HOST -p $DB_PORT -U $DB_USER -c "CREATE DATABASE $DB_NAME;" 2>/dev/null; then
            print_success "Base de données '$DB_NAME' créée avec succès"
        else
            print_warning "Impossible de créer la base de données. Elle existe peut-être déjà ou vous n'avez pas les permissions."
        fi
    fi
fi

echo ""

# Configuration des secrets
print_status "Configuration des secrets..."

# Générer un secret JWT aléatoire
JWT_SECRET=$(openssl rand -base64 64 2>/dev/null || echo "votre_secret_jwt_tres_long_et_complexe_$(date +%s)")

if [ -f .env ]; then
    sed -i.bak "s/JWT_SECRET=.*/JWT_SECRET=$JWT_SECRET/" .env
    print_success "Secret JWT généré et configuré"
fi

echo ""

# Vérification de la configuration
print_status "Vérification de la configuration..."

# Vérifier que les variables critiques sont définies
if [ -f .env ]; then
    if grep -q "JWT_SECRET=" .env && grep -q "DB_HOST=" .env; then
        print_success "Configuration de base complète"
    else
        print_warning "Configuration incomplète. Vérifiez le fichier .env"
    fi
fi

echo ""

# Tests de base
print_status "Tests de base..."

# Test de la syntaxe Node.js
if node -c src/server.js 2>/dev/null; then
    print_success "Syntaxe du serveur valide"
else
    print_error "Erreur de syntaxe dans le serveur"
    exit 1
fi

echo ""

# Instructions finales
print_success "Installation terminée avec succès ! 🎉"
echo ""
echo "📋 Prochaines étapes :"
echo "1. Éditer le fichier .env avec vos valeurs"
echo "2. Démarrer PostgreSQL et Redis"
echo "3. Lancer le serveur : npm run dev"
echo "4. Tester l'API : http://localhost:3000"
echo ""
echo "📚 Documentation :"
echo "- README.md : Guide complet"
echo "- docs/app-store-guide.md : Guide de publication"
echo ""
echo "🔧 Commandes utiles :"
echo "- npm run dev     : Démarrer en développement"
echo "- npm start       : Démarrer en production"
echo "- npm test        : Lancer les tests"
echo "- npm run migrate : Exécuter les migrations"
echo ""

# Vérifier si l'utilisateur veut démarrer le serveur
read -p "Voulez-vous démarrer le serveur maintenant ? (y/n): " -n 1 -r
echo

if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo ""
    print_status "Démarrage du serveur en mode développement..."
    echo "Appuyez sur Ctrl+C pour arrêter"
    echo ""
    npm run dev
fi

echo ""
print_success "Merci d'avoir choisi le Backend Idée ! 🚀" 