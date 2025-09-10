#!/usr/bin/env node

const { Client } = require('pg');
require('dotenv').config();

const configureDatabase = async () => {
  const client = new Client({
    host: process.env.DB_HOST || 'localhost',
    port: process.env.DB_PORT || 5432,
    database: process.env.DB_NAME || 'idee_db',
    user: process.env.DB_USER || 'postgres',
    password: process.env.DB_PASSWORD || '',
  });

  try {
    console.log('🔌 Connexion à la base de données existante...');
    await client.connect();
    console.log('✅ Connexion établie');

    // Vérifier les tables existantes
    console.log('\n📋 Tables existantes :');
    const tablesResult = await client.query(`
      SELECT table_name 
      FROM information_schema.tables 
      WHERE table_schema = 'public' 
      ORDER BY table_name;
    `);
    
    tablesResult.rows.forEach(row => {
      console.log(`   - ${row.table_name}`);
    });

    // Vérifier si notre table app_users existe déjà
    const appUsersExists = tablesResult.rows.some(row => row.table_name === 'app_users');
    
    if (appUsersExists) {
      console.log('\n⚠️  La table "app_users" existe déjà');
      console.log('   Voulez-vous la supprimer et la recréer ? (Ctrl+C pour annuler)');
      await new Promise(resolve => setTimeout(resolve, 5000));
      
      console.log('🗑️  Suppression de la table app_users...');
      await client.query('DROP TABLE IF EXISTS app_users CASCADE;');
    }

    // Vérifier si nos autres tables existent
    const categoriesExists = tablesResult.rows.some(row => row.table_name === 'categories');
    const ideasExists = tablesResult.rows.some(row => row.table_name === 'ideas');

    if (categoriesExists || ideasExists) {
      console.log('\n⚠️  Des tables de l\'application existent déjà');
      console.log('   Voulez-vous les supprimer et les recréer ? (Ctrl+C pour annuler)');
      await new Promise(resolve => setTimeout(resolve, 5000));
      
      console.log('🗑️  Suppression des tables existantes...');
      await client.query('DROP TABLE IF EXISTS ideas CASCADE;');
      await client.query('DROP TABLE IF EXISTS categories CASCADE;');
    }

    console.log('\n✅ Base de données prête pour l\'application');
    console.log('\n🚀 Vous pouvez maintenant démarrer l\'application avec :');
    console.log('   node start-with-data.js');

  } catch (error) {
    console.error('❌ Erreur lors de la configuration :', error.message);
    
    if (error.code === 'ECONNREFUSED') {
      console.log('\n💡 Solutions possibles :');
      console.log('   1. Vérifier que PostgreSQL est démarré : brew services start postgresql');
      console.log('   2. Vérifier les paramètres de connexion dans .env');
      console.log('   3. Créer la base de données : createdb idee_db');
    }
    
    process.exit(1);
  } finally {
    await client.end();
  }
};

configureDatabase();
