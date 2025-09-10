const express = require('express');
const { Idea, Category } = require('../models');
const router = express.Router();

// GET /api/favorites - Récupérer les favoris de l'utilisateur
router.get('/', async (req, res) => {
  try {
    const { page = 1, limit = 50 } = req.query;
    const offset = (page - 1) * limit;
    
    const { count, rows: ideas } = await Idea.findAndCountAll({
      where: { isFavorite: true },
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
    console.error('Erreur lors de la récupération des favoris:', error);
    res.status(500).json({
      success: false,
      error: 'Erreur interne du serveur',
      message: 'Impossible de récupérer les favoris',
    });
  }
});

// POST /api/favorites/:id - Ajouter une idée aux favoris
router.post('/:id', async (req, res) => {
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
    
    if (idea.isFavorite) {
      return res.status(409).json({
        success: false,
        error: 'Déjà en favori',
        message: 'Cette idée est déjà dans vos favoris',
      });
    }
    
    await idea.toggleFavorite();
    
    res.json({
      success: true,
      data: idea,
      message: 'Idée ajoutée aux favoris',
    });
  } catch (error) {
    console.error('Erreur lors de l\'ajout aux favoris:', error);
    res.status(500).json({
      success: false,
      error: 'Erreur interne du serveur',
      message: 'Impossible d\'ajouter aux favoris',
    });
  }
});

// DELETE /api/favorites/:id - Retirer une idée des favoris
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
    
    if (!idea.isFavorite) {
      return res.status(409).json({
        success: false,
        error: 'Pas en favori',
        message: 'Cette idée n\'est pas dans vos favoris',
      });
    }
    
    await idea.toggleFavorite();
    
    res.json({
      success: true,
      data: idea,
      message: 'Idée retirée des favoris',
    });
  } catch (error) {
    console.error('Erreur lors de la suppression des favoris:', error);
    res.status(500).json({
      success: false,
      error: 'Erreur interne du serveur',
      message: 'Impossible de retirer des favoris',
    });
  }
});

// POST /api/favorites/:id/toggle - Basculer le statut favori
router.post('/:id/toggle', async (req, res) => {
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
    
    const wasFavorite = idea.isFavorite;
    await idea.toggleFavorite();
    
    res.json({
      success: true,
      data: idea,
      message: idea.isFavorite ? 'Idée ajoutée aux favoris' : 'Idée retirée des favoris',
    });
  } catch (error) {
    console.error('Erreur lors du basculement des favoris:', error);
    res.status(500).json({
      success: false,
      error: 'Erreur interne du serveur',
      message: 'Impossible de basculer le statut favori',
    });
  }
});

// GET /api/favorites/count - Récupérer le nombre de favoris
router.get('/count', async (req, res) => {
  try {
    const count = await Idea.count({ where: { isFavorite: true } });
    
    res.json({
      success: true,
      data: { count },
    });
  } catch (error) {
    console.error('Erreur lors du comptage des favoris:', error);
    res.status(500).json({
      success: false,
      error: 'Erreur interne du serveur',
      message: 'Impossible de compter les favoris',
    });
  }
});

// DELETE /api/favorites - Supprimer tous les favoris
router.delete('/', async (req, res) => {
  try {
    const { confirm } = req.body;
    
    if (!confirm) {
      return res.status(400).json({
        success: false,
        error: 'Confirmation requise',
        message: 'Vous devez confirmer la suppression de tous les favoris',
      });
    }
    
    await Idea.update(
      { isFavorite: false },
      { where: { isFavorite: true } }
    );
    
    res.json({
      success: true,
      message: 'Tous les favoris ont été supprimés',
    });
  } catch (error) {
    console.error('Erreur lors de la suppression de tous les favoris:', error);
    res.status(500).json({
      success: false,
      error: 'Erreur interne du serveur',
      message: 'Impossible de supprimer tous les favoris',
    });
  }
});

module.exports = router;
