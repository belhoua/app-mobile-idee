const express = require('express');
const { Category } = require('../models');
const router = express.Router();

// GET /api/categories - Récupérer toutes les catégories
router.get('/', async (req, res) => {
  try {
    const categories = await Category.findActive();
    
    res.json({
      success: true,
      data: categories,
      count: categories.length,
    });
  } catch (error) {
    console.error('Erreur lors de la récupération des catégories:', error);
    res.status(500).json({
      success: false,
      error: 'Erreur interne du serveur',
      message: 'Impossible de récupérer les catégories',
    });
  }
});

// GET /api/categories/:id - Récupérer une catégorie par ID
router.get('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const category = await Category.findByPk(id);
    
    if (!category) {
      return res.status(404).json({
        success: false,
        error: 'Catégorie non trouvée',
        message: `Aucune catégorie trouvée avec l'ID ${id}`,
      });
    }
    
    res.json({
      success: true,
      data: category,
    });
  } catch (error) {
    console.error('Erreur lors de la récupération de la catégorie:', error);
    res.status(500).json({
      success: false,
      error: 'Erreur interne du serveur',
      message: 'Impossible de récupérer la catégorie',
    });
  }
});

// GET /api/categories/name/:name - Récupérer une catégorie par nom
router.get('/name/:name', async (req, res) => {
  try {
    const { name } = req.params;
    const category = await Category.findByName(name);
    
    if (!category) {
      return res.status(404).json({
        success: false,
        error: 'Catégorie non trouvée',
        message: `Aucune catégorie trouvée avec le nom ${name}`,
      });
    }
    
    res.json({
      success: true,
      data: category,
    });
  } catch (error) {
    console.error('Erreur lors de la récupération de la catégorie:', error);
    res.status(500).json({
      success: false,
      error: 'Erreur interne du serveur',
      message: 'Impossible de récupérer la catégorie',
    });
  }
});

// POST /api/categories - Créer une nouvelle catégorie
router.post('/', async (req, res) => {
  try {
    const { name, displayName, icon, color, description, sortOrder } = req.body;
    
    // Validation des données requises
    if (!name || !displayName || !icon || !color || !description) {
      return res.status(400).json({
        success: false,
        error: 'Données manquantes',
        message: 'Tous les champs obligatoires doivent être fournis',
      });
    }
    
    // Vérifier si la catégorie existe déjà
    const existingCategory = await Category.findByName(name);
    if (existingCategory) {
      return res.status(409).json({
        success: false,
        error: 'Catégorie existante',
        message: `Une catégorie avec le nom ${name} existe déjà`,
      });
    }
    
    const category = await Category.create({
      name,
      displayName,
      icon,
      color,
      description,
      sortOrder: sortOrder || 0,
    });
    
    res.status(201).json({
      success: true,
      data: category,
      message: 'Catégorie créée avec succès',
    });
  } catch (error) {
    console.error('Erreur lors de la création de la catégorie:', error);
    res.status(500).json({
      success: false,
      error: 'Erreur interne du serveur',
      message: 'Impossible de créer la catégorie',
    });
  }
});

// PUT /api/categories/:id - Mettre à jour une catégorie
router.put('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const { displayName, icon, color, description, isActive, sortOrder } = req.body;
    
    const category = await Category.findByPk(id);
    if (!category) {
      return res.status(404).json({
        success: false,
        error: 'Catégorie non trouvée',
        message: `Aucune catégorie trouvée avec l'ID ${id}`,
      });
    }
    
    // Mettre à jour les champs fournis
    if (displayName !== undefined) category.displayName = displayName;
    if (icon !== undefined) category.icon = icon;
    if (color !== undefined) category.color = color;
    if (description !== undefined) category.description = description;
    if (isActive !== undefined) category.isActive = isActive;
    if (sortOrder !== undefined) category.sortOrder = sortOrder;
    
    await category.save();
    
    res.json({
      success: true,
      data: category,
      message: 'Catégorie mise à jour avec succès',
    });
  } catch (error) {
    console.error('Erreur lors de la mise à jour de la catégorie:', error);
    res.status(500).json({
      success: false,
      error: 'Erreur interne du serveur',
      message: 'Impossible de mettre à jour la catégorie',
    });
  }
});

// DELETE /api/categories/:id - Supprimer une catégorie
router.delete('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    
    const category = await Category.findByPk(id);
    if (!category) {
      return res.status(404).json({
        success: false,
        error: 'Catégorie non trouvée',
        message: `Aucune catégorie trouvée avec l'ID ${id}`,
      });
    }
    
    // Vérifier s'il y a des idées associées
    const ideasCount = await category.countIdeas();
    if (ideasCount > 0) {
      return res.status(409).json({
        success: false,
        error: 'Catégorie en cours d\'utilisation',
        message: `Impossible de supprimer la catégorie car ${ideasCount} idée(s) y sont associées`,
      });
    }
    
    await category.destroy();
    
    res.json({
      success: true,
      message: 'Catégorie supprimée avec succès',
    });
  } catch (error) {
    console.error('Erreur lors de la suppression de la catégorie:', error);
    res.status(500).json({
      success: false,
      error: 'Erreur interne du serveur',
      message: 'Impossible de supprimer la catégorie',
    });
  }
});

module.exports = router;
