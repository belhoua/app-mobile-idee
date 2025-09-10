const jwt = require('jsonwebtoken');
const User = require('../models/User');

/**
 * Middleware pour vérifier l'authentification JWT
 */
const authenticateToken = async (req, res, next) => {
  try {
    // Récupérer le token depuis les headers
    const authHeader = req.headers.authorization;
    const token = authHeader && authHeader.split(' ')[1]; // Bearer TOKEN

    if (!token) {
      return res.status(401).json({
        error: 'Token manquant',
        message: 'Token d\'authentification requis'
      });
    }

    // Vérifier le token
    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    
    // Vérifier que l'utilisateur existe et est actif
    const user = await User.findByPk(decoded.userId);
    if (!user) {
      return res.status(401).json({
        error: 'Utilisateur non trouvé',
        message: 'Token invalide'
      });
    }

    if (!user.isActive) {
      return res.status(403).json({
        error: 'Compte désactivé',
        message: 'Votre compte a été désactivé'
      });
    }

    // Ajouter les informations de l'utilisateur à la requête
    req.user = {
      id: user.id,
      email: user.email,
      username: user.username,
      role: user.role,
      isVerified: user.isVerified
    };

    next();
  } catch (error) {
    if (error.name === 'JsonWebTokenError') {
      return res.status(401).json({
        error: 'Token invalide',
        message: 'Token d\'authentification invalide'
      });
    }
    
    if (error.name === 'TokenExpiredError') {
      return res.status(401).json({
        error: 'Token expiré',
        message: 'Token d\'authentification expiré'
      });
    }

    console.error('Erreur d\'authentification:', error);
    return res.status(500).json({
      error: 'Erreur d\'authentification',
      message: 'Impossible de vérifier l\'authentification'
    });
  }
};

/**
 * Middleware pour vérifier les rôles spécifiques
 */
const requireRole = (...roles) => {
  return (req, res, next) => {
    if (!req.user) {
      return res.status(401).json({
        error: 'Non authentifié',
        message: 'Authentification requise'
      });
    }

    if (!roles.includes(req.user.role)) {
      return res.status(403).json({
        error: 'Accès refusé',
        message: 'Vous n\'avez pas les permissions nécessaires'
      });
    }

    next();
  };
};

/**
 * Middleware pour vérifier que l'utilisateur est vérifié
 */
const requireVerified = (req, res, next) => {
  if (!req.user) {
    return res.status(401).json({
      error: 'Non authentifié',
      message: 'Authentification requise'
    });
  }

  if (!req.user.isVerified) {
    return res.status(403).json({
      error: 'Compte non vérifié',
      message: 'Veuillez vérifier votre compte avant de continuer'
    });
  }

  next();
};

/**
 * Middleware pour vérifier la propriété d'une ressource
 */
const requireOwnership = (resourceModel, resourceIdField = 'id') => {
  return async (req, res, next) => {
    try {
      if (!req.user) {
        return res.status(401).json({
          error: 'Non authentifié',
          message: 'Authentification requise'
        });
      }

      const resourceId = req.params[resourceIdField];
      if (!resourceId) {
        return res.status(400).json({
          error: 'ID manquant',
          message: 'ID de la ressource requis'
        });
      }

      // Trouver la ressource
      const resource = await resourceModel.findByPk(resourceId);
      if (!resource) {
        return res.status(404).json({
          error: 'Ressource non trouvée',
          message: 'La ressource demandée n\'existe pas'
        });
      }

      // Vérifier la propriété (sauf pour les admins)
      if (req.user.role !== 'admin' && resource.userId !== req.user.id) {
        return res.status(403).json({
          error: 'Accès refusé',
          message: 'Vous n\'êtes pas autorisé à accéder à cette ressource'
        });
      }

      // Ajouter la ressource à la requête
      req.resource = resource;
      next();
    } catch (error) {
      console.error('Erreur lors de la vérification de propriété:', error);
      return res.status(500).json({
        error: 'Erreur interne',
        message: 'Impossible de vérifier les permissions'
      });
    }
  };
};

/**
 * Middleware pour vérifier les permissions d'administration
 */
const requireAdmin = requireRole('admin');

/**
 * Middleware pour vérifier les permissions de modération
 */
const requireModerator = requireRole('admin', 'moderator');

module.exports = {
  authenticateToken,
  requireRole,
  requireVerified,
  requireOwnership,
  requireAdmin,
  requireModerator
}; 