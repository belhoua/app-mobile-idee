#!/usr/bin/env node

const { syncDatabase } = require('./src/models');
const seedDatabase = require('./src/database/seed');

const startWithExistingDb = async () => {
  try {
    console.log('🚀 Démarrage avec base de données existante...');
    
    // Vérifier la connexion à la base existante
    console.log('🔍 Vérification de la base de données...');
    
    // Synchroniser la base de données (créer nos tables)
    await syncDatabase();
    console.log('✅ Tables de l\'application créées/synchronisées');
    
    // Remplir avec des données
    console.log('🌱 Ajout des données de l\'application...');
    await seedDatabase();
    
    // Démarrer le serveur
    console.log('🌐 Démarrage du serveur...');
    require('./src/server');
    
  } catch (error) {
    console.error('❌ Erreur lors du démarrage:', error);
    
    if (error.message.includes('relation "app_users" already exists')) {
      console.log('\n💡 La table app_users existe déjà. Utilisez :');
      console.log('   node configure-existing-db.js');
    }
    
    process.exit(1);
  }
};

startWithExistingDb();
