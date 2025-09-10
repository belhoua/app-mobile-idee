#!/usr/bin/env node

const express = require('express');
const cors = require('cors');
const { Client } = require('pg');

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(cors());
app.use(express.json());

// Connexion à la base de données
const client = new Client({
  host: process.env.DB_HOST || 'localhost',
  port: process.env.DB_PORT || 5432,
  database: process.env.DB_NAME || 'idee_db',
  user: process.env.DB_USER || 'mac',
  password: process.env.DB_PASSWORD || '',
});

// Connexion à la base
client.connect()
  .then(() => console.log('✅ Connexion à la base de données établie'))
  .catch(err => console.error('❌ Erreur de connexion à la base:', err));

// Routes
app.get('/', (req, res) => {
  res.json({
    message: 'API Idée - Générateur d\'idées créatives',
    version: 'v1',
    status: 'online',
    timestamp: new Date().toISOString()
  });
});

// GET /api/ideas - Récupérer toutes les idées
app.get('/api/ideas', async (req, res) => {
  try {
    const result = await client.query(`
      SELECT id, title, description, category, difficulty, budget, 
             tags, estimated_time, estimated_cost, language, metadata,
             is_public, view_count, like_count, favorite_count,
             created_at, updated_at
      FROM ideas 
      WHERE is_public = true 
      ORDER BY created_at DESC
    `);
    
    res.json({
      success: true,
      data: result.rows,
      count: result.rows.length
    });
  } catch (error) {
    console.error('Erreur lors de la récupération des idées:', error);
    res.status(500).json({
      success: false,
      error: 'Erreur interne du serveur',
      message: 'Impossible de récupérer les idées'
    });
  }
});

// GET /api/ideas/random - Idée aléatoire
app.get('/api/ideas/random', async (req, res) => {
  try {
    const { category, difficulty, budget } = req.query;
    
    let whereClause = 'WHERE is_public = true';
    const params = [];
    let paramCount = 0;
    
    if (category) {
      paramCount++;
      whereClause += ` AND category = $${paramCount}`;
      params.push(category);
    }
    if (difficulty) {
      paramCount++;
      whereClause += ` AND difficulty = $${paramCount}`;
      params.push(difficulty);
    }
    if (budget) {
      paramCount++;
      whereClause += ` AND budget = $${paramCount}`;
      params.push(budget);
    }
    
    const result = await client.query(`
      SELECT id, title, description, category, difficulty, budget, 
             tags, estimated_time, estimated_cost, language, metadata,
             is_public, view_count, like_count, favorite_count,
             created_at, updated_at
      FROM ideas 
      ${whereClause}
      ORDER BY RANDOM()
      LIMIT 1
    `, params);
    
    if (result.rows.length === 0) {
      return res.status(404).json({
        success: false,
        error: 'Aucune idée trouvée',
        message: 'Aucune idée ne correspond aux critères spécifiés'
      });
    }
    
    // Incrémenter le compteur de vues
    await client.query(
      'UPDATE ideas SET view_count = view_count + 1 WHERE id = $1',
      [result.rows[0].id]
    );
    
    res.json({
      success: true,
      data: result.rows[0]
    });
  } catch (error) {
    console.error('Erreur lors de la génération d\'idée aléatoire:', error);
    res.status(500).json({
      success: false,
      error: 'Erreur interne du serveur',
      message: 'Impossible de générer une idée aléatoire'
    });
  }
});

// GET /api/ideas/search - Recherche d'idées
app.get('/api/ideas/search', async (req, res) => {
  try {
    const { q: query } = req.query;
    
    if (!query || query.trim().length < 2) {
      return res.status(400).json({
        success: false,
        error: 'Requête de recherche invalide',
        message: 'La requête de recherche doit contenir au moins 2 caractères'
      });
    }
    
    const result = await client.query(`
      SELECT id, title, description, category, difficulty, budget, 
             tags, estimated_time, estimated_cost, language, metadata,
             is_public, view_count, like_count, favorite_count,
             created_at, updated_at
      FROM ideas 
      WHERE is_public = true 
      AND (
        title ILIKE $1 OR 
        description ILIKE $1 OR 
        $2 = ANY(tags)
      )
      ORDER BY created_at DESC
    `, [`%${query}%`, query]);
    
    res.json({
      success: true,
      data: result.rows,
      query,
      count: result.rows.length
    });
  } catch (error) {
    console.error('Erreur lors de la recherche:', error);
    res.status(500).json({
      success: false,
      error: 'Erreur interne du serveur',
      message: 'Impossible de rechercher les idées'
    });
  }
});

// GET /api/ideas/category/:category - Idées par catégorie
app.get('/api/ideas/category/:category', async (req, res) => {
  try {
    const { category } = req.params;
    const { difficulty, budget } = req.query;
    
    let whereClause = 'WHERE is_public = true AND category = $1';
    const params = [category];
    let paramCount = 1;
    
    if (difficulty) {
      paramCount++;
      whereClause += ` AND difficulty = $${paramCount}`;
      params.push(difficulty);
    }
    if (budget) {
      paramCount++;
      whereClause += ` AND budget = $${paramCount}`;
      params.push(budget);
    }
    
    const result = await client.query(`
      SELECT id, title, description, category, difficulty, budget, 
             tags, estimated_time, estimated_cost, language, metadata,
             is_public, view_count, like_count, favorite_count,
             created_at, updated_at
      FROM ideas 
      ${whereClause}
      ORDER BY created_at DESC
    `, params);
    
    res.json({
      success: true,
      data: result.rows,
      category,
      count: result.rows.length
    });
  } catch (error) {
    console.error('Erreur lors de la récupération des idées par catégorie:', error);
    res.status(500).json({
      success: false,
      error: 'Erreur interne du serveur',
      message: 'Impossible de récupérer les idées de cette catégorie'
    });
  }
});

// GET /api/favorites - Favoris
app.get('/api/favorites', async (req, res) => {
  try {
    const result = await client.query(`
      SELECT id, title, description, category, difficulty, budget, 
             tags, estimated_time, estimated_cost, language, metadata,
             is_public, view_count, like_count, favorite_count,
             created_at, updated_at
      FROM ideas 
      WHERE is_public = true AND favorite_count > 0
      ORDER BY created_at DESC
    `);
    
    res.json({
      success: true,
      data: result.rows,
      count: result.rows.length
    });
  } catch (error) {
    console.error('Erreur lors de la récupération des favoris:', error);
    res.status(500).json({
      success: false,
      error: 'Erreur interne du serveur',
      message: 'Impossible de récupérer les favoris'
    });
  }
});

// GET /api/analytics/stats - Statistiques
app.get('/api/analytics/stats', async (req, res) => {
  try {
    const totalIdeas = await client.query('SELECT COUNT(*) FROM ideas WHERE is_public = true');
    const totalFavorites = await client.query('SELECT COUNT(*) FROM ideas WHERE favorite_count > 0');
    const categoryStats = await client.query(`
      SELECT category, COUNT(*) as count 
      FROM ideas 
      WHERE is_public = true 
      GROUP BY category 
      ORDER BY count DESC
    `);
    
    res.json({
      success: true,
      data: {
        totalIdeas: parseInt(totalIdeas.rows[0].count),
        totalFavorites: parseInt(totalFavorites.rows[0].count),
        byCategory: categoryStats.rows.reduce((acc, row) => {
          acc[row.category] = parseInt(row.count);
          return acc;
        }, {})
      }
    });
  } catch (error) {
    console.error('Erreur lors de la récupération des statistiques:', error);
    res.status(500).json({
      success: false,
      error: 'Erreur interne du serveur',
      message: 'Impossible de récupérer les statistiques'
    });
  }
});

// Démarrer le serveur
app.listen(PORT, () => {
  console.log(`🚀 Serveur démarré sur le port ${PORT}`);
  console.log(`📱 API disponible sur http://localhost:${PORT}`);
  console.log(`🌍 Environnement: ${process.env.NODE_ENV || 'development'}`);
});

// Gestion gracieuse de l'arrêt
process.on('SIGTERM', () => {
  console.log('🛑 Signal SIGTERM reçu, arrêt gracieux...');
  client.end();
  process.exit(0);
});

process.on('SIGINT', () => {
  console.log('🛑 Signal SIGINT reçu, arrêt gracieux...');
  client.end();
  process.exit(0);
});
