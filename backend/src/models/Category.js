const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/database');

const Category = sequelize.define('Category', {
  id: {
    type: DataTypes.INTEGER,
    primaryKey: true,
    autoIncrement: true,
  },
  name: {
    type: DataTypes.STRING(50),
    allowNull: false,
    unique: true,
    validate: {
      notEmpty: true,
      len: [1, 50],
    },
  },
  displayName: {
    type: DataTypes.STRING(100),
    allowNull: false,
    validate: {
      notEmpty: true,
      len: [1, 100],
    },
  },
  icon: {
    type: DataTypes.STRING(50),
    allowNull: false,
    validate: {
      notEmpty: true,
    },
  },
  color: {
    type: DataTypes.STRING(7), // Format hex #RRGGBB
    allowNull: false,
    validate: {
      is: /^#[0-9A-F]{6}$/i,
    },
  },
  description: {
    type: DataTypes.TEXT,
    allowNull: false,
    validate: {
      notEmpty: true,
    },
  },
  isActive: {
    type: DataTypes.BOOLEAN,
    defaultValue: true,
  },
  sortOrder: {
    type: DataTypes.INTEGER,
    defaultValue: 0,
  },
  createdAt: {
    type: DataTypes.DATE,
    defaultValue: DataTypes.NOW,
  },
  updatedAt: {
    type: DataTypes.DATE,
    defaultValue: DataTypes.NOW,
  },
}, {
  tableName: 'categories',
  timestamps: true,
  indexes: [
    {
      unique: true,
      fields: ['name'],
    },
    {
      fields: ['isActive'],
    },
    {
      fields: ['sortOrder'],
    },
  ],
});

// Méthodes d'instance
Category.prototype.toJSON = function() {
  const values = Object.assign({}, this.get());
  return values;
};

// Méthodes statiques
Category.findByName = async function(name) {
  return await this.findOne({ where: { name } });
};

Category.findActive = async function() {
  return await this.findAll({ 
    where: { isActive: true },
    order: [['sortOrder', 'ASC'], ['displayName', 'ASC']]
  });
};

module.exports = Category;
