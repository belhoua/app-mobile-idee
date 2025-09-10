const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/database');

const Idea = sequelize.define('Idea', {
  id: {
    type: DataTypes.UUID,
    primaryKey: true,
    defaultValue: DataTypes.UUIDV4,
  },
  title: {
    type: DataTypes.STRING(200),
    allowNull: false,
    validate: {
      notEmpty: true,
      len: [1, 200],
    },
  },
  description: {
    type: DataTypes.TEXT,
    allowNull: false,
    validate: {
      notEmpty: true,
      len: [10, 2000],
    },
  },
  category: {
    type: DataTypes.STRING(50),
    allowNull: false,
    validate: {
      notEmpty: true,
      isIn: [
        'business', 'creativity', 'technology', 'hobbies', 'cooking',
        'travel', 'fitness', 'diy', 'social', 'education'
      ],
    },
  },
  difficulty: {
    type: DataTypes.ENUM('Facile', 'Moyen', 'Difficile'),
    allowNull: false,
    defaultValue: 'Moyen',
  },
  budget: {
    type: DataTypes.ENUM('Gratuit', 'Peu cher', 'Investissement'),
    allowNull: false,
    defaultValue: 'Peu cher',
  },
  content: {
    type: DataTypes.JSONB,
    defaultValue: {
      tips: [],
      steps: [],
      materials: [],
      resources: []
    },
  },
  estimated_time: {
    type: DataTypes.INTEGER,
    allowNull: true,
  },
  estimated_cost: {
    type: DataTypes.DECIMAL(10, 2),
    allowNull: true,
  },
  tags: {
    type: DataTypes.ARRAY(DataTypes.STRING(255)),
    defaultValue: [],
  },
  images: {
    type: DataTypes.ARRAY(DataTypes.STRING(255)),
    defaultValue: [],
  },
  is_public: {
    type: DataTypes.BOOLEAN,
    defaultValue: true,
  },
  is_featured: {
    type: DataTypes.BOOLEAN,
    defaultValue: false,
  },
  is_approved: {
    type: DataTypes.BOOLEAN,
    defaultValue: true,
  },
  view_count: {
    type: DataTypes.INTEGER,
    defaultValue: 0,
  },
  like_count: {
    type: DataTypes.INTEGER,
    defaultValue: 0,
  },
  favorite_count: {
    type: DataTypes.INTEGER,
    defaultValue: 0,
  },
  share_count: {
    type: DataTypes.INTEGER,
    defaultValue: 0,
  },
  rating: {
    type: DataTypes.DECIMAL(3, 2),
    defaultValue: 0,
  },
  rating_count: {
    type: DataTypes.INTEGER,
    defaultValue: 0,
  },
  language: {
    type: DataTypes.STRING(10),
    defaultValue: 'fr',
  },
  metadata: {
    type: DataTypes.JSONB,
    defaultValue: {
      season: 'all',
      ageGroup: 'all',
      location: 'anywhere',
      groupSize: 'individual'
    },
  },
  created_at: {
    type: DataTypes.DATE,
    defaultValue: DataTypes.NOW,
  },
  updated_at: {
    type: DataTypes.DATE,
    defaultValue: DataTypes.NOW,
  },
}, {
  tableName: 'ideas',
  timestamps: true,
  indexes: [
    {
      fields: ['category'],
    },
    {
      fields: ['difficulty'],
    },
    {
      fields: ['budget'],
    },
    {
      fields: ['isFavorite'],
    },
    {
      fields: ['userId'],
    },
    {
      fields: ['isPublic'],
    },
    {
      fields: ['createdAt'],
    },
    {
      fields: ['title'],
      type: 'FULLTEXT',
    },
    {
      fields: ['description'],
      type: 'FULLTEXT',
    },
  ],
});

// Méthodes d'instance
Idea.prototype.toJSON = function() {
  const values = Object.assign({}, this.get());
  return values;
};

Idea.prototype.incrementViews = async function() {
  this.viewsCount += 1;
  await this.save();
};

Idea.prototype.incrementLikes = async function() {
  this.likesCount += 1;
  await this.save();
};

Idea.prototype.toggleFavorite = async function() {
  this.isFavorite = !this.isFavorite;
  await this.save();
  return this.isFavorite;
};

// Méthodes statiques
Idea.findByCategory = async function(category, options = {}) {
  const { limit = 50, offset = 0, difficulty, budget, isPublic = true } = options;
  
  const where = { category, isPublic };
  if (difficulty) where.difficulty = difficulty;
  if (budget) where.budget = budget;
  
  return await this.findAndCountAll({
    where,
    limit,
    offset,
    order: [['createdAt', 'DESC']],
  });
};

Idea.search = async function(query, options = {}) {
  const { limit = 50, offset = 0, category, difficulty, budget } = options;
  
  const where = {
    isPublic: true,
    [sequelize.Op.or]: [
      { title: { [sequelize.Op.iLike]: `%${query}%` } },
      { description: { [sequelize.Op.iLike]: `%${query}%` } },
      { tags: { [sequelize.Op.contains]: [query] } },
    ],
  };
  
  if (category) where.category = category;
  if (difficulty) where.difficulty = difficulty;
  if (budget) where.budget = budget;
  
  return await this.findAndCountAll({
    where,
    limit,
    offset,
    order: [['createdAt', 'DESC']],
  });
};

Idea.getRandom = async function(options = {}) {
  const { category, difficulty, budget, limit = 1 } = options;
  
  const where = { isPublic: true };
  if (category) where.category = category;
  if (difficulty) where.difficulty = difficulty;
  if (budget) where.budget = budget;
  
  const count = await this.count({ where });
  if (count === 0) return null;
  
  const randomOffset = Math.floor(Math.random() * count);
  
  return await this.findOne({
    where,
    offset: randomOffset,
    limit,
  });
};

Idea.getStatistics = async function() {
  const stats = await this.findAll({
    attributes: [
      'category',
      [sequelize.fn('COUNT', sequelize.col('id')), 'count'],
    ],
    where: { isPublic: true },
    group: ['category'],
  });
  
  const totalIdeas = await this.count({ where: { isPublic: true } });
  const totalFavorites = await this.count({ where: { isFavorite: true } });
  
  return {
    totalIdeas,
    totalFavorites,
    byCategory: stats.reduce((acc, stat) => {
      acc[stat.category] = parseInt(stat.dataValues.count);
      return acc;
    }, {}),
  };
};

module.exports = Idea;