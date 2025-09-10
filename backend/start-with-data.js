#!/usr/bin/env node

const { syncDatabase } = require('./src/models');
const seedDatabase = require('./src/database/seed');

const startWithData = async () => {
  try {
    console.log('🚀 Démarrage du serveur avec données...');
    
    // Synchroniser la base de données
    await syncDatabase();
    
    // Remplir avec des données
    await seedDatabase();
    
    // Démarrer le serveur
    require('./src/server');
    
  } catch (error) {
    console.error('❌ Erreur lors du démarrage:', error);
    process.exit(1);
  }
};

startWithData();
