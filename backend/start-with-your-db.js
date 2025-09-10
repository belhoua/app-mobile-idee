#!/usr/bin/env node

const { syncDatabase } = require('./src/models');
const seedExistingDatabase = require('./seed-existing-db');

const startWithYourDatabase = async () => {
  try {
    console.log('🚀 Démarrage avec votre base de données existante...');
    
    // Synchroniser les modèles avec la base existante
    console.log('🔗 Synchronisation des modèles...');
    await syncDatabase();
    console.log('✅ Modèles synchronisés');
    
    // Remplir avec des données si nécessaire
    console.log('🌱 Vérification et ajout de données...');
    await seedExistingDatabase();
    
    // Démarrer le serveur
    console.log('🌐 Démarrage du serveur...');
    require('./src/server');
    
  } catch (error) {
    console.error('❌ Erreur lors du démarrage:', error);
    process.exit(1);
  }
};

startWithYourDatabase();
