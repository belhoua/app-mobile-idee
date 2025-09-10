const express = require('express');
const { User } = require('../models');
const router = express.Router();

// GET /api/users/profile - Récupérer le profil utilisateur
router.get('/profile', async (req, res) => {
  try {
    // Pour l'instant, retourner un profil par défaut
    // Dans une vraie app, on utiliserait l'authentification JWT
    res.json({
      success: true,
      data: {
        id: 'default-user',
        username: 'utilisateur',
        email: 'user@example.com',
        first_name: 'Utilisateur',
        last_name: 'Test',
        is_active: true,
        is_verified: true,
        role: 'user',
        preferences: {
          theme: 'light',
          language: 'fr',
          notifications: true
        }
      }
    });
  } catch (error) {
    console.error('Erreur lors de la récupération du profil:', error);
    res.status(500).json({
      success: false,
      error: 'Erreur interne du serveur',
      message: 'Impossible de récupérer le profil',
    });
  }
});

// PUT /api/users/profile - Mettre à jour le profil utilisateur
router.put('/profile', async (req, res) => {
  try {
    const { first_name, last_name, preferences } = req.body;
    
    // Pour l'instant, retourner un succès
    // Dans une vraie app, on mettrait à jour en base
    res.json({
      success: true,
      data: {
        first_name: first_name || 'Utilisateur',
        last_name: last_name || 'Test',
        preferences: preferences || {}
      },
      message: 'Profil mis à jour avec succès',
    });
  } catch (error) {
    console.error('Erreur lors de la mise à jour du profil:', error);
    res.status(500).json({
      success: false,
      error: 'Erreur interne du serveur',
      message: 'Impossible de mettre à jour le profil',
    });
  }
});

// DELETE /api/users/profile - Supprimer le compte utilisateur
router.delete('/profile', async (req, res) => {
  try {
    // Pour l'instant, retourner un succès
    // Dans une vraie app, on supprimerait le compte
    res.json({
      success: true,
      message: 'Compte supprimé avec succès',
    });
  } catch (error) {
    console.error('Erreur lors de la suppression du compte:', error);
    res.status(500).json({
      success: false,
      error: 'Erreur interne du serveur',
      message: 'Impossible de supprimer le compte',
    });
  }
});

module.exports = router;
