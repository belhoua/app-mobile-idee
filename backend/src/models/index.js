const { sequelize } = require('../config/database');
const User = require('./User');
const Category = require('./Category');
const Idea = require('./Idea');

// Définir les associations
User.hasMany(Idea, { foreignKey: 'userId', as: 'ideas' });
Idea.belongsTo(User, { foreignKey: 'userId', as: 'user' });

Category.hasMany(Idea, { foreignKey: 'category', sourceKey: 'name', as: 'ideas' });
Idea.belongsTo(Category, { foreignKey: 'category', targetKey: 'name', as: 'categoryInfo' });

// Synchroniser la base de données
const syncDatabase = async () => {
  try {
    await sequelize.authenticate();
    console.log('✅ Connexion à la base de données établie');
    
    // Synchroniser les modèles
    await sequelize.sync({ force: false }); // force: true pour recréer les tables
    console.log('✅ Modèles synchronisés avec la base de données');
    
    return true;
  } catch (error) {
    console.error('❌ Erreur lors de la synchronisation de la base de données:', error);
    throw error;
  }
};

module.exports = {
  sequelize,
  User,
  Category,
  Idea,
  syncDatabase,
};