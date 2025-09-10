const express = require('express');
const { User } = require('../models');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const router = express.Router();

// POST /api/auth/register - Inscription
router.post('/register', async (req, res) => {
  try {
    const { username, email, password, first_name, last_name } = req.body;
    
    // Validation des données requises
    if (!username || !email || !password) {
      return res.status(400).json({
        success: false,
        error: 'Données manquantes',
        message: 'Username, email et password sont obligatoires',
      });
    }
    
    // Vérifier si l'utilisateur existe déjà
    const existingUser = await User.findOne({
      where: { email: email }
    });
    
    if (existingUser) {
      return res.status(409).json({
        success: false,
        error: 'Utilisateur existant',
        message: 'Un utilisateur avec cet email existe déjà',
      });
    }
    
    // Hasher le mot de passe
    const hashedPassword = await bcrypt.hash(password, 12);
    
    // Créer l'utilisateur
    const user = await User.create({
      username,
      email,
      password: hashedPassword,
      first_name: first_name || null,
      last_name: last_name || null,
    });
    
    // Générer le token JWT
    const token = jwt.sign(
      { userId: user.id, email: user.email },
      process.env.JWT_SECRET || 'default-secret',
      { expiresIn: process.env.JWT_EXPIRES_IN || '7d' }
    );
    
    res.status(201).json({
      success: true,
      data: {
        user: user.toJSON(),
        token,
      },
      message: 'Utilisateur créé avec succès',
    });
  } catch (error) {
    console.error('Erreur lors de l\'inscription:', error);
    res.status(500).json({
      success: false,
      error: 'Erreur interne du serveur',
      message: 'Impossible de créer l\'utilisateur',
    });
  }
});

// POST /api/auth/login - Connexion
router.post('/login', async (req, res) => {
  try {
    const { email, password } = req.body;
    
    // Validation des données requises
    if (!email || !password) {
      return res.status(400).json({
        success: false,
        error: 'Données manquantes',
        message: 'Email et password sont obligatoires',
      });
    }
    
    // Trouver l'utilisateur
    const user = await User.findOne({
      where: { email: email }
    });
    
    if (!user) {
      return res.status(401).json({
        success: false,
        error: 'Identifiants invalides',
        message: 'Email ou mot de passe incorrect',
      });
    }
    
    // Vérifier le mot de passe
    const isValidPassword = await user.validatePassword(password);
    
    if (!isValidPassword) {
      return res.status(401).json({
        success: false,
        error: 'Identifiants invalides',
        message: 'Email ou mot de passe incorrect',
      });
    }
    
    // Mettre à jour la dernière connexion
    await user.updateLastLogin();
    
    // Générer le token JWT
    const token = jwt.sign(
      { userId: user.id, email: user.email },
      process.env.JWT_SECRET || 'default-secret',
      { expiresIn: process.env.JWT_EXPIRES_IN || '7d' }
    );
    
    res.json({
      success: true,
      data: {
        user: user.toJSON(),
        token,
      },
      message: 'Connexion réussie',
    });
  } catch (error) {
    console.error('Erreur lors de la connexion:', error);
    res.status(500).json({
      success: false,
      error: 'Erreur interne du serveur',
      message: 'Impossible de se connecter',
    });
  }
});

// POST /api/auth/logout - Déconnexion
router.post('/logout', async (req, res) => {
  try {
    // Dans une vraie app, on invaliderait le token
    res.json({
      success: true,
      message: 'Déconnexion réussie',
    });
  } catch (error) {
    console.error('Erreur lors de la déconnexion:', error);
    res.status(500).json({
      success: false,
      error: 'Erreur interne du serveur',
      message: 'Impossible de se déconnecter',
    });
  }
});

// GET /api/auth/verify - Vérifier le token
router.get('/verify', async (req, res) => {
  try {
    const token = req.headers.authorization?.replace('Bearer ', '');
    
    if (!token) {
      return res.status(401).json({
        success: false,
        error: 'Token manquant',
        message: 'Token d\'authentification requis',
      });
    }
    
    // Vérifier le token
    const decoded = jwt.verify(token, process.env.JWT_SECRET || 'default-secret');
    
    // Trouver l'utilisateur
    const user = await User.findByPk(decoded.userId);
    
    if (!user) {
      return res.status(401).json({
        success: false,
        error: 'Token invalide',
        message: 'Utilisateur non trouvé',
      });
    }
    
    res.json({
      success: true,
      data: {
        user: user.toJSON(),
        valid: true,
      },
    });
  } catch (error) {
    console.error('Erreur lors de la vérification du token:', error);
    res.status(401).json({
      success: false,
      error: 'Token invalide',
      message: 'Token d\'authentification invalide',
    });
  }
});

module.exports = router; 