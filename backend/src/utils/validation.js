const Joi = require('joi');

// Schéma de validation pour l'inscription
const registrationSchema = Joi.object({
  username: Joi.string()
    .min(3)
    .max(50)
    .pattern(/^[a-zA-Z0-9_]+$/)
    .required()
    .messages({
      'string.min': 'Le nom d\'utilisateur doit contenir au moins 3 caractères',
      'string.max': 'Le nom d\'utilisateur ne peut pas dépasser 50 caractères',
      'string.pattern.base': 'Le nom d\'utilisateur ne peut contenir que des lettres, chiffres et underscores',
      'any.required': 'Le nom d\'utilisateur est requis'
    }),

  email: Joi.string()
    .email()
    .max(255)
    .required()
    .messages({
      'string.email': 'L\'adresse email doit être valide',
      'string.max': 'L\'adresse email ne peut pas dépasser 255 caractères',
      'any.required': 'L\'adresse email est requise'
    }),

  password: Joi.string()
    .min(8)
    .max(255)
    .pattern(/^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&])[A-Za-z\d@$!%*?&]/)
    .required()
    .messages({
      'string.min': 'Le mot de passe doit contenir au moins 8 caractères',
      'string.max': 'Le mot de passe ne peut pas dépasser 255 caractères',
      'string.pattern.base': 'Le mot de passe doit contenir au moins une minuscule, une majuscule, un chiffre et un caractère spécial',
      'any.required': 'Le mot de passe est requis'
    }),

  firstName: Joi.string()
    .max(100)
    .optional()
    .messages({
      'string.max': 'Le prénom ne peut pas dépasser 100 caractères'
    }),

  lastName: Joi.string()
    .max(100)
    .optional()
    .messages({
      'string.max': 'Le nom de famille ne peut pas dépasser 100 caractères'
    })
});

// Schéma de validation pour la connexion
const loginSchema = Joi.object({
  email: Joi.string()
    .email()
    .required()
    .messages({
      'string.email': 'L\'adresse email doit être valide',
      'any.required': 'L\'adresse email est requise'
    }),

  password: Joi.string()
    .required()
    .messages({
      'any.required': 'Le mot de passe est requis'
    })
});

// Schéma de validation pour la mise à jour du profil
const profileUpdateSchema = Joi.object({
  firstName: Joi.string()
    .max(100)
    .optional()
    .messages({
      'string.max': 'Le prénom ne peut pas dépasser 100 caractères'
    }),

  lastName: Joi.string()
    .max(100)
    .optional()
    .messages({
      'string.max': 'Le nom de famille ne peut pas dépasser 100 caractères'
    }),

  bio: Joi.string()
    .max(500)
    .optional()
    .messages({
      'string.max': 'La bio ne peut pas dépasser 500 caractères'
    }),

  preferences: Joi.object({
    language: Joi.string().valid('fr', 'en', 'es').optional(),
    theme: Joi.string().valid('light', 'dark', 'auto').optional(),
    notifications: Joi.object({
      email: Joi.boolean().optional(),
      push: Joi.boolean().optional(),
      weeklyDigest: Joi.boolean().optional()
    }).optional(),
    categories: Joi.array().items(Joi.string()).optional(),
    difficulty: Joi.string().valid('all', 'Facile', 'Moyen', 'Difficile').optional(),
    budget: Joi.string().valid('all', 'Gratuit', 'Peu cher', 'Investissement').optional()
  }).optional()
});

// Schéma de validation pour la création d'une idée
const ideaCreateSchema = Joi.object({
  title: Joi.string()
    .min(5)
    .max(200)
    .required()
    .messages({
      'string.min': 'Le titre doit contenir au moins 5 caractères',
      'string.max': 'Le titre ne peut pas dépasser 200 caractères',
      'any.required': 'Le titre est requis'
    }),

  description: Joi.string()
    .min(20)
    .max(2000)
    .required()
    .messages({
      'string.min': 'La description doit contenir au moins 20 caractères',
      'string.max': 'La description ne peut pas dépasser 2000 caractères',
      'any.required': 'La description est requise'
    }),

  category: Joi.string()
    .valid('business', 'creativity', 'technology', 'hobbies', 'cooking', 'travel', 'fitness', 'diy', 'social', 'education')
    .required()
    .messages({
      'any.only': 'Catégorie invalide',
      'any.required': 'La catégorie est requise'
    }),

  difficulty: Joi.string()
    .valid('Facile', 'Moyen', 'Difficile')
    .required()
    .messages({
      'any.only': 'Difficulté invalide',
      'any.required': 'La difficulté est requise'
    }),

  budget: Joi.string()
    .valid('Gratuit', 'Peu cher', 'Investissement')
    .required()
    .messages({
      'any.only': 'Budget invalide',
      'any.required': 'Le budget est requis'
    }),

  estimatedTime: Joi.number()
    .integer()
    .min(1)
    .optional()
    .messages({
      'number.base': 'Le temps estimé doit être un nombre',
      'number.integer': 'Le temps estimé doit être un nombre entier',
      'number.min': 'Le temps estimé doit être supérieur à 0'
    }),

  estimatedCost: Joi.number()
    .min(0)
    .precision(2)
    .optional()
    .messages({
      'number.base': 'Le coût estimé doit être un nombre',
      'number.min': 'Le coût estimé ne peut pas être négatif',
      'number.precision': 'Le coût estimé ne peut avoir que 2 décimales'
    }),

  tags: Joi.array()
    .items(Joi.string().max(50))
    .max(10)
    .optional()
    .messages({
      'array.max': 'Vous ne pouvez pas ajouter plus de 10 tags',
      'string.max': 'Chaque tag ne peut pas dépasser 50 caractères'
    }),

  isPublic: Joi.boolean().optional(),
  language: Joi.string().valid('fr', 'en', 'es').optional()
});

// Schéma de validation pour la recherche
const searchSchema = Joi.object({
  query: Joi.string()
    .min(1)
    .max(100)
    .optional()
    .messages({
      'string.min': 'La requête de recherche doit contenir au moins 1 caractère',
      'string.max': 'La requête de recherche ne peut pas dépasser 100 caractères'
    }),

  category: Joi.string()
    .valid('business', 'creativity', 'technology', 'hobbies', 'cooking', 'travel', 'fitness', 'diy', 'social', 'education')
    .optional()
    .messages({
      'any.only': 'Catégorie invalide'
    }),

  difficulty: Joi.string()
    .valid('Facile', 'Moyen', 'Difficile')
    .optional()
    .messages({
      'any.only': 'Difficulté invalide'
    }),

  budget: Joi.string()
    .valid('Gratuit', 'Peu cher', 'Investissement')
    .optional()
    .messages({
      'any.only': 'Budget invalide'
    }),

  language: Joi.string()
    .valid('fr', 'en', 'es')
    .optional()
    .messages({
      'any.only': 'Langue invalide'
    }),

  page: Joi.number()
    .integer()
    .min(1)
    .optional()
    .messages({
      'number.base': 'Le numéro de page doit être un nombre',
      'number.integer': 'Le numéro de page doit être un nombre entier',
      'number.min': 'Le numéro de page doit être supérieur à 0'
    }),

  limit: Joi.number()
    .integer()
    .min(1)
    .max(100)
    .optional()
    .messages({
      'number.base': 'La limite doit être un nombre',
      'number.integer': 'La limite doit être un nombre entier',
      'number.min': 'La limite doit être supérieure à 0',
      'number.max': 'La limite ne peut pas dépasser 100'
    })
});

// Fonctions de validation
const validateRegistration = (data) => {
  return registrationSchema.validate(data);
};

const validateLogin = (data) => {
  return loginSchema.validate(data);
};

const validateProfileUpdate = (data) => {
  return profileUpdateSchema.validate(data);
};

const validateIdeaCreate = (data) => {
  return ideaCreateSchema.validate(data);
};

const validateSearch = (data) => {
  return searchSchema.validate(data);
};

module.exports = {
  validateRegistration,
  validateLogin,
  validateProfileUpdate,
  validateIdeaCreate,
  validateSearch,
  registrationSchema,
  loginSchema,
  profileUpdateSchema,
  ideaCreateSchema,
  searchSchema
}; 