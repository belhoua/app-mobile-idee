const { Sequelize } = require('sequelize');
require('dotenv').config();

// Configuration de la base de données
const sequelize = new Sequelize(
  process.env.DB_NAME || 'idee_db',
  process.env.DB_USER || 'postgres',
  process.env.DB_PASSWORD || '',
  {
    host: process.env.DB_HOST || 'localhost',
    port: process.env.DB_PORT || 5432,
    dialect: 'postgres',
    logging: process.env.NODE_ENV === 'development' ? console.log : false,
    pool: {
      max: 20, // Nombre maximum de connexions
      min: 0,  // Nombre minimum de connexions
      acquire: 30000, // Temps maximum pour acquérir une connexion
      idle: 10000 // Temps maximum qu'une connexion peut rester inactive
    },
    define: {
      timestamps: true, // Ajoute automatiquement createdAt et updatedAt
      underscored: true, // Utilise snake_case pour les noms de colonnes
      freezeTableName: true // Ne pas pluraliser les noms de tables
    }
  }
);

// Test de connexion
const testConnection = async () => {
  try {
    await sequelize.authenticate();
    console.log('✅ Connexion à la base de données réussie');
    
    // Synchronisation des modèles (en développement)
    if (process.env.NODE_ENV === 'development') {
      await sequelize.sync({ alter: true });
      console.log('🔄 Modèles synchronisés avec la base de données');
    }
  } catch (error) {
    console.error('❌ Erreur de connexion à la base de données:', error);
    process.exit(1);
  }
};

// Fonction pour fermer la connexion
const closeConnection = async () => {
  try {
    await sequelize.close();
    console.log('🔒 Connexion à la base de données fermée');
  } catch (error) {
    console.error('❌ Erreur lors de la fermeture de la connexion:', error);
  }
};

module.exports = {
  sequelize,
  testConnection,
  closeConnection
}; 