const express = require('express');
const { Idea, Category } = require('../models');
const { Op } = require('sequelize');
const router = express.Router();

// GET /api/ideas - Récupérer toutes les idées
router.get('/', async (req, res) => {
  try {
    const { 
      page = 1, 
      limit = 50, 
      category, 
      difficulty, 
      budget, 
      isPublic = true 
    } = req.query;
    
    const offset = (page - 1) * limit;
    const where = { isPublic: isPublic === 'true' };
    
    if (category) where.category = category;
    if (difficulty) where.difficulty = difficulty;
    if (budget) where.budget = budget;
    
    const { count, rows: ideas } = await Idea.findAndCountAll({
      where,
      limit: parseInt(limit),
      offset,
      order: [['createdAt', 'DESC']],
      include: [
        {
          model: Category,
          as: 'categoryInfo',
          attributes: ['displayName', 'icon', 'color'],
        },
      ],
    });
    
    res.json({
      success: true,
      data: ideas,
      pagination: {
        page: parseInt(page),
        limit: parseInt(limit),
        total: count,
        pages: Math.ceil(count / limit),
      },
    });
  } catch (error) {
    console.error('Erreur lors de la récupération des idées:', error);
    res.status(500).json({
      success: false,
      error: 'Erreur interne du serveur',
      message: 'Impossible de récupérer les idées',
    });
  }
});

// GET /api/ideas/random - Générer une idée aléatoire
router.get('/random', async (req, res) => {
  try {
    const { category, difficulty, budget } = req.query;
    
    const idea = await Idea.getRandom({
      category,
      difficulty,
      budget,
    });
    
    if (!idea) {
      return res.status(404).json({
        success: false,
        error: 'Aucune idée trouvée',
        message: 'Aucune idée ne correspond aux critères spécifiés',
      });
    }
    
    // Incrémenter le compteur de vues
    await idea.incrementViews();
    
    res.json({
      success: true,
      data: idea,
    });
  } catch (error) {
    console.error('Erreur lors de la génération d\'idée aléatoire:', error);
    res.status(500).json({
      success: false,
      error: 'Erreur interne du serveur',
      message: 'Impossible de générer une idée aléatoire',
    });
  }
});

// GET /api/ideas/search - Rechercher des idées
router.get('/search', async (req, res) => {
  try {
    const { 
      q: query, 
      page = 1, 
      limit = 50, 
      category, 
      difficulty, 
      budget 
    } = req.query;
    
    if (!query || query.trim().length < 2) {
      return res.status(400).json({
        success: false,
        error: 'Requête de recherche invalide',
        message: 'La requête de recherche doit contenir au moins 2 caractères',
      });
    }
    
    const offset = (page - 1) * limit;
    const { count, rows: ideas } = await Idea.search(query, {
      limit: parseInt(limit),
      offset,
      category,
      difficulty,
      budget,
    });
    
    res.json({
      success: true,
      data: ideas,
      query,
      pagination: {
        page: parseInt(page),
        limit: parseInt(limit),
        total: count,
        pages: Math.ceil(count / limit),
      },
    });
  } catch (error) {
    console.error('Erreur lors de la recherche d\'idées:', error);
    res.status(500).json({
      success: false,
      error: 'Erreur interne du serveur',
      message: 'Impossible de rechercher les idées',
    });
  }
});

// GET /api/ideas/category/:category - Récupérer les idées par catégorie
router.get('/category/:category', async (req, res) => {
  try {
    const { category } = req.params;
    const { 
      page = 1, 
      limit = 50, 
      difficulty, 
      budget 
    } = req.query;
    
    const offset = (page - 1) * limit;
    const { count, rows: ideas } = await Idea.findByCategory(category, {
      limit: parseInt(limit),
      offset,
      difficulty,
      budget,
    });
    
    res.json({
      success: true,
      data: ideas,
      category,
      pagination: {
        page: parseInt(page),
        limit: parseInt(limit),
        total: count,
        pages: Math.ceil(count / limit),
      },
    });
  } catch (error) {
    console.error('Erreur lors de la récupération des idées par catégorie:', error);
    res.status(500).json({
      success: false,
      error: 'Erreur interne du serveur',
      message: 'Impossible de récupérer les idées de cette catégorie',
    });
  }
});

// GET /api/ideas/:id - Récupérer une idée par ID
router.get('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const idea = await Idea.findByPk(id, {
      include: [
        {
          model: Category,
          as: 'categoryInfo',
          attributes: ['displayName', 'icon', 'color'],
        },
      ],
    });
    
    if (!idea) {
      return res.status(404).json({
        success: false,
        error: 'Idée non trouvée',
        message: `Aucune idée trouvée avec l'ID ${id}`,
      });
    }
    
    // Incrémenter le compteur de vues
    await idea.incrementViews();
    
    res.json({
      success: true,
      data: idea,
    });
  } catch (error) {
    console.error('Erreur lors de la récupération de l\'idée:', error);
    res.status(500).json({
      success: false,
      error: 'Erreur interne du serveur',
      message: 'Impossible de récupérer l\'idée',
    });
  }
});

// POST /api/ideas - Créer une nouvelle idée
router.post('/', async (req, res) => {
  try {
    const { 
      title, 
      description, 
      category, 
      difficulty = 'Facile', 
      budget = 'Gratuit',
      tags = [],
      isPublic = true 
    } = req.body;
    
    // Validation des données requises
    if (!title || !description || !category) {
      return res.status(400).json({
        success: false,
        error: 'Données manquantes',
        message: 'Le titre, la description et la catégorie sont obligatoires',
      });
    }
    
    // Vérifier que la catégorie existe
    const categoryExists = await Category.findByName(category);
    if (!categoryExists) {
      return res.status(400).json({
        success: false,
        error: 'Catégorie invalide',
        message: `La catégorie ${category} n'existe pas`,
      });
    }
    
    const idea = await Idea.create({
      title,
      description,
      category,
      difficulty,
      budget,
      tags,
      isPublic,
      userId: req.user?.id, // Si authentification activée
    });
    
    res.status(201).json({
      success: true,
      data: idea,
      message: 'Idée créée avec succès',
    });
  } catch (error) {
    console.error('Erreur lors de la création de l\'idée:', error);
    res.status(500).json({
      success: false,
      error: 'Erreur interne du serveur',
      message: 'Impossible de créer l\'idée',
    });
  }
});

// PUT /api/ideas/:id - Mettre à jour une idée
router.put('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const { 
      title, 
      description, 
      category, 
      difficulty, 
      budget, 
      tags, 
      isPublic 
    } = req.body;
    
    const idea = await Idea.findByPk(id);
    if (!idea) {
      return res.status(404).json({
        success: false,
        error: 'Idée non trouvée',
        message: `Aucune idée trouvée avec l'ID ${id}`,
      });
    }
    
    // Vérifier les permissions (si authentification activée)
    if (req.user && idea.userId !== req.user.id) {
      return res.status(403).json({
        success: false,
        error: 'Accès refusé',
        message: 'Vous ne pouvez pas modifier cette idée',
      });
    }
    
    // Mettre à jour les champs fournis
    if (title !== undefined) idea.title = title;
    if (description !== undefined) idea.description = description;
    if (category !== undefined) {
      const categoryExists = await Category.findByName(category);
      if (!categoryExists) {
        return res.status(400).json({
          success: false,
          error: 'Catégorie invalide',
          message: `La catégorie ${category} n'existe pas`,
        });
      }
      idea.category = category;
    }
    if (difficulty !== undefined) idea.difficulty = difficulty;
    if (budget !== undefined) idea.budget = budget;
    if (tags !== undefined) idea.tags = tags;
    if (isPublic !== undefined) idea.isPublic = isPublic;
    
    await idea.save();
    
    res.json({
      success: true,
      data: idea,
      message: 'Idée mise à jour avec succès',
    });
  } catch (error) {
    console.error('Erreur lors de la mise à jour de l\'idée:', error);
    res.status(500).json({
      success: false,
      error: 'Erreur interne du serveur',
      message: 'Impossible de mettre à jour l\'idée',
    });
  }
});

// DELETE /api/ideas/:id - Supprimer une idée
router.delete('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    
    const idea = await Idea.findByPk(id);
    if (!idea) {
      return res.status(404).json({
        success: false,
        error: 'Idée non trouvée',
        message: `Aucune idée trouvée avec l'ID ${id}`,
      });
    }
    
    // Vérifier les permissions (si authentification activée)
    if (req.user && idea.userId !== req.user.id) {
      return res.status(403).json({
        success: false,
        error: 'Accès refusé',
        message: 'Vous ne pouvez pas supprimer cette idée',
      });
    }
    
    await idea.destroy();
    
    res.json({
      success: true,
      message: 'Idée supprimée avec succès',
    });
  } catch (error) {
    console.error('Erreur lors de la suppression de l\'idée:', error);
    res.status(500).json({
      success: false,
      error: 'Erreur interne du serveur',
      message: 'Impossible de supprimer l\'idée',
    });
  }
});

// POST /api/ideas/:id/like - Liker une idée
router.post('/:id/like', async (req, res) => {
  try {
    const { id } = req.params;
    
    const idea = await Idea.findByPk(id);
    if (!idea) {
      return res.status(404).json({
        success: false,
        error: 'Idée non trouvée',
        message: `Aucune idée trouvée avec l'ID ${id}`,
      });
    }
    
    await idea.incrementLikes();
    
    res.json({
      success: true,
      data: { likesCount: idea.likesCount },
      message: 'Idée likée avec succès',
    });
  } catch (error) {
    console.error('Erreur lors du like de l\'idée:', error);
    res.status(500).json({
      success: false,
      error: 'Erreur interne du serveur',
      message: 'Impossible de liker l\'idée',
    });
  }
});

module.exports = router;
