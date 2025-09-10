const jwt = require('jsonwebtoken');
const User = require('../models/User');
const { validateRegistration, validateLogin } = require('../utils/validation');

class AuthController {
  // Inscription d'un nouvel utilisateur
  static async register(req, res) {
    try {
      // Validation des données
      const { error } = validateRegistration(req.body);
      if (error) {
        return res.status(400).json({
          error: 'Données invalides',
          details: error.details[0].message
        });
      }

      const { username, email, password, firstName, lastName } = req.body;

      // Vérifier si l'utilisateur existe déjà
      const existingUser = await User.findOne({
        where: {
          [require('sequelize').Op.or]: [
            { email: email.toLowerCase() },
            { username: username.toLowerCase() }
          ]
        }
      });

      if (existingUser) {
        return res.status(409).json({
          error: 'Utilisateur déjà existant',
          message: existingUser.email === email.toLowerCase() 
            ? 'Cette adresse email est déjà utilisée' 
            : 'Ce nom d\'utilisateur est déjà pris'
        });
      }

      // Créer le nouvel utilisateur
      const user = await User.create({
        username: username.toLowerCase(),
        email: email.toLowerCase(),
        password,
        firstName,
        lastName
      });

      // Générer le token JWT
      const token = jwt.sign(
        { userId: user.id, email: user.email, role: user.role },
        process.env.JWT_SECRET,
        { expiresIn: process.env.JWT_EXPIRES_IN || '7d' }
      );

      // Réponse de succès
      res.status(201).json({
        message: 'Utilisateur créé avec succès',
        user: user.toJSON(),
        token,
        expiresIn: process.env.JWT_EXPIRES_IN || '7d'
      });

    } catch (error) {
      console.error('Erreur lors de l\'inscription:', error);
      res.status(500).json({
        error: 'Erreur lors de l\'inscription',
        message: 'Impossible de créer l\'utilisateur'
      });
    }
  }

  // Connexion d'un utilisateur
  static async login(req, res) {
    try {
      // Validation des données
      const { error } = validateLogin(req.body);
      if (error) {
        return res.status(400).json({
          error: 'Données invalides',
          details: error.details[0].message
        });
      }

      const { email, password } = req.body;

      // Trouver l'utilisateur
      const user = await User.findByEmail(email);
      if (!user) {
        return res.status(401).json({
          error: 'Authentification échouée',
          message: 'Email ou mot de passe incorrect'
        });
      }

      // Vérifier le mot de passe
      const isValidPassword = await user.validatePassword(password);
      if (!isValidPassword) {
        return res.status(401).json({
          error: 'Authentification échouée',
          message: 'Email ou mot de passe incorrect'
        });
      }

      // Vérifier si l'utilisateur est actif
      if (!user.isActive) {
        return res.status(403).json({
          error: 'Compte désactivé',
          message: 'Votre compte a été désactivé. Contactez le support.'
        });
      }

      // Mettre à jour les statistiques de connexion
      user.lastLogin = new Date();
      user.loginCount += 1;
      await user.save();

      // Générer le token JWT
      const token = jwt.sign(
        { userId: user.id, email: user.email, role: user.role },
        process.env.JWT_SECRET,
        { expiresIn: process.env.JWT_EXPIRES_IN || '7d' }
      );

      // Réponse de succès
      res.json({
        message: 'Connexion réussie',
        user: user.toJSON(),
        token,
        expiresIn: process.env.JWT_EXPIRES_IN || '7d'
      });

    } catch (error) {
      console.error('Erreur lors de la connexion:', error);
      res.status(500).json({
        error: 'Erreur lors de la connexion',
        message: 'Impossible de se connecter'
      });
    }
  }

  // Vérification du token JWT
  static async verifyToken(req, res) {
    try {
      const token = req.headers.authorization?.split(' ')[1];
      
      if (!token) {
        return res.status(401).json({
          error: 'Token manquant',
          message: 'Token d\'authentification requis'
        });
      }

      // Vérifier le token
      const decoded = jwt.verify(token, process.env.JWT_SECRET);
      
      // Trouver l'utilisateur
      const user = await User.findByPk(decoded.userId);
      if (!user || !user.isActive) {
        return res.status(401).json({
          error: 'Token invalide',
          message: 'Utilisateur non trouvé ou compte désactivé'
        });
      }

      res.json({
        message: 'Token valide',
        user: user.toJSON(),
        token: token
      });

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

      console.error('Erreur lors de la vérification du token:', error);
      res.status(500).json({
        error: 'Erreur lors de la vérification',
        message: 'Impossible de vérifier le token'
      });
    }
  }

  // Rafraîchir le token
  static async refreshToken(req, res) {
    try {
      const token = req.headers.authorization?.split(' ')[1];
      
      if (!token) {
        return res.status(401).json({
          error: 'Token manquant',
          message: 'Token d\'authentification requis'
        });
      }

      // Vérifier le token actuel
      const decoded = jwt.verify(token, process.env.JWT_SECRET, { ignoreExpiration: true });
      
      // Trouver l'utilisateur
      const user = await User.findByPk(decoded.userId);
      if (!user || !user.isActive) {
        return res.status(401).json({
          error: 'Token invalide',
          message: 'Utilisateur non trouvé ou compte désactivé'
        });
      }

      // Générer un nouveau token
      const newToken = jwt.sign(
        { userId: user.id, email: user.email, role: user.role },
        process.env.JWT_SECRET,
        { expiresIn: process.env.JWT_EXPIRES_IN || '7d' }
      );

      res.json({
        message: 'Token rafraîchi avec succès',
        token: newToken,
        expiresIn: process.env.JWT_EXPIRES_IN || '7d'
      });

    } catch (error) {
      console.error('Erreur lors du rafraîchissement du token:', error);
      res.status(500).json({
        error: 'Erreur lors du rafraîchissement',
        message: 'Impossible de rafraîchir le token'
      });
    }
  }

  // Déconnexion (invalidation du token côté client)
  static async logout(req, res) {
    try {
      // Note: En production, vous pourriez vouloir ajouter le token à une liste noire
      res.json({
        message: 'Déconnexion réussie',
        note: 'Le token a été invalidé côté client'
      });
    } catch (error) {
      console.error('Erreur lors de la déconnexion:', error);
      res.status(500).json({
        error: 'Erreur lors de la déconnexion',
        message: 'Impossible de se déconnecter'
      });
    }
  }

  // Mot de passe oublié
  static async forgotPassword(req, res) {
    try {
      const { email } = req.body;

      if (!email) {
        return res.status(400).json({
          error: 'Email requis',
          message: 'Veuillez fournir votre adresse email'
        });
      }

      // Trouver l'utilisateur
      const user = await User.findByEmail(email);
      if (!user) {
        // Pour des raisons de sécurité, ne pas révéler si l'email existe
        return res.json({
          message: 'Si cet email existe, un lien de réinitialisation a été envoyé'
        });
      }

      // Générer un token de réinitialisation
      const resetToken = jwt.sign(
        { userId: user.id, type: 'password_reset' },
        process.env.JWT_SECRET,
        { expiresIn: '1h' }
      );

      // TODO: Envoyer l'email avec le lien de réinitialisation
      // Pour l'instant, on simule l'envoi

      res.json({
        message: 'Si cet email existe, un lien de réinitialisation a été envoyé',
        note: 'En développement, le token est affiché dans la console',
        resetToken: process.env.NODE_ENV === 'development' ? resetToken : undefined
      });

    } catch (error) {
      console.error('Erreur lors de la demande de réinitialisation:', error);
      res.status(500).json({
        error: 'Erreur lors de la demande',
        message: 'Impossible de traiter la demande'
      });
    }
  }
}

module.exports = AuthController; 