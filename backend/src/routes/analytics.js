const express = require('express');
const { Idea, Category } = require('../models');
const { Op } = require('sequelize');
const router = express.Router();

// GET /api/analytics/stats - Récupérer les statistiques générales
router.get('/stats', async (req, res) => {
  try {
    const stats = await Idea.getStatistics();
    
    // Statistiques supplémentaires
    const totalCategories = await Category.count({ where: { isActive: true } });
    const totalPublicIdeas = await Idea.count({ where: { isPublic: true } });
    const totalPrivateIdeas = await Idea.count({ where: { isPublic: false } });
    
    // Idées les plus populaires
    const popularIdeas = await Idea.findAll({
      where: { isPublic: true },
      order: [['viewsCount', 'DESC']],
      limit: 10,
      attributes: ['id', 'title', 'viewsCount', 'likesCount', 'category'],
    });
    
    // Idées récentes
    const recentIdeas = await Idea.findAll({
      where: { isPublic: true },
      order: [['createdAt', 'DESC']],
      limit: 10,
      attributes: ['id', 'title', 'createdAt', 'category'],
    });
    
    res.json({
      success: true,
      data: {
        ...stats,
        totalCategories,
        totalPublicIdeas,
        totalPrivateIdeas,
        popularIdeas,
        recentIdeas,
      },
    });
  } catch (error) {
    console.error('Erreur lors de la récupération des statistiques:', error);
    res.status(500).json({
      success: false,
      error: 'Erreur interne du serveur',
      message: 'Impossible de récupérer les statistiques',
    });
  }
});

// GET /api/analytics/categories - Statistiques par catégorie
router.get('/categories', async (req, res) => {
  try {
    const { period = 'all' } = req.query;
    
    let dateFilter = {};
    if (period === 'week') {
      const oneWeekAgo = new Date();
      oneWeekAgo.setDate(oneWeekAgo.getDate() - 7);
      dateFilter = { createdAt: { [Op.gte]: oneWeekAgo } };
    } else if (period === 'month') {
      const oneMonthAgo = new Date();
      oneMonthAgo.setDate(oneMonthAgo.getDate() - 30);
      dateFilter = { createdAt: { [Op.gte]: oneMonthAgo } };
    }
    
    const categoryStats = await Idea.findAll({
      attributes: [
        'category',
        [sequelize.fn('COUNT', sequelize.col('id')), 'totalIdeas'],
        [sequelize.fn('COUNT', sequelize.literal('CASE WHEN "isFavorite" = true THEN 1 END')), 'favoriteIdeas'],
        [sequelize.fn('AVG', sequelize.col('viewsCount')), 'avgViews'],
        [sequelize.fn('AVG', sequelize.col('likesCount')), 'avgLikes'],
      ],
      where: {
        isPublic: true,
        ...dateFilter,
      },
      group: ['category'],
      order: [[sequelize.literal('totalIdeas'), 'DESC']],
    });
    
    res.json({
      success: true,
      data: categoryStats,
      period,
    });
  } catch (error) {
    console.error('Erreur lors de la récupération des statistiques par catégorie:', error);
    res.status(500).json({
      success: false,
      error: 'Erreur interne du serveur',
      message: 'Impossible de récupérer les statistiques par catégorie',
    });
  }
});

// GET /api/analytics/difficulty - Statistiques par difficulté
router.get('/difficulty', async (req, res) => {
  try {
    const difficultyStats = await Idea.findAll({
      attributes: [
        'difficulty',
        [sequelize.fn('COUNT', sequelize.col('id')), 'count'],
        [sequelize.fn('AVG', sequelize.col('viewsCount')), 'avgViews'],
        [sequelize.fn('AVG', sequelize.col('likesCount')), 'avgLikes'],
      ],
      where: { isPublic: true },
      group: ['difficulty'],
      order: [[sequelize.literal('count'), 'DESC']],
    });
    
    res.json({
      success: true,
      data: difficultyStats,
    });
  } catch (error) {
    console.error('Erreur lors de la récupération des statistiques par difficulté:', error);
    res.status(500).json({
      success: false,
      error: 'Erreur interne du serveur',
      message: 'Impossible de récupérer les statistiques par difficulté',
    });
  }
});

// GET /api/analytics/budget - Statistiques par budget
router.get('/budget', async (req, res) => {
  try {
    const budgetStats = await Idea.findAll({
      attributes: [
        'budget',
        [sequelize.fn('COUNT', sequelize.col('id')), 'count'],
        [sequelize.fn('AVG', sequelize.col('viewsCount')), 'avgViews'],
        [sequelize.fn('AVG', sequelize.col('likesCount')), 'avgLikes'],
      ],
      where: { isPublic: true },
      group: ['budget'],
      order: [[sequelize.literal('count'), 'DESC']],
    });
    
    res.json({
      success: true,
      data: budgetStats,
    });
  } catch (error) {
    console.error('Erreur lors de la récupération des statistiques par budget:', error);
    res.status(500).json({
      success: false,
      error: 'Erreur interne du serveur',
      message: 'Impossible de récupérer les statistiques par budget',
    });
  }
});

// GET /api/analytics/trending - Idées tendances
router.get('/trending', async (req, res) => {
  try {
    const { limit = 20 } = req.query;
    
    // Idées avec le plus de vues récemment
    const trendingIdeas = await Idea.findAll({
      where: { 
        isPublic: true,
        createdAt: {
          [Op.gte]: new Date(Date.now() - 7 * 24 * 60 * 60 * 1000) // 7 derniers jours
        }
      },
      order: [
        ['viewsCount', 'DESC'],
        ['likesCount', 'DESC'],
        ['createdAt', 'DESC']
      ],
      limit: parseInt(limit),
      attributes: ['id', 'title', 'category', 'viewsCount', 'likesCount', 'createdAt'],
    });
    
    res.json({
      success: true,
      data: trendingIdeas,
    });
  } catch (error) {
    console.error('Erreur lors de la récupération des idées tendances:', error);
    res.status(500).json({
      success: false,
      error: 'Erreur interne du serveur',
      message: 'Impossible de récupérer les idées tendances',
    });
  }
});

// GET /api/analytics/search - Statistiques de recherche
router.get('/search', async (req, res) => {
  try {
    const { q: query, limit = 10 } = req.query;
    
    if (!query || query.trim().length < 2) {
      return res.status(400).json({
        success: false,
        error: 'Requête de recherche invalide',
        message: 'La requête de recherche doit contenir au moins 2 caractères',
      });
    }
    
    const searchResults = await Idea.findAll({
      where: {
        isPublic: true,
        [Op.or]: [
          { title: { [Op.iLike]: `%${query}%` } },
          { description: { [Op.iLike]: `%${query}%` } },
          { tags: { [Op.contains]: [query] } },
        ],
      },
      order: [
        ['viewsCount', 'DESC'],
        ['likesCount', 'DESC']
      ],
      limit: parseInt(limit),
      attributes: ['id', 'title', 'category', 'viewsCount', 'likesCount'],
    });
    
    res.json({
      success: true,
      data: searchResults,
      query,
    });
  } catch (error) {
    console.error('Erreur lors de la recherche:', error);
    res.status(500).json({
      success: false,
      error: 'Erreur interne du serveur',
      message: 'Impossible d\'effectuer la recherche',
    });
  }
});

module.exports = router;
