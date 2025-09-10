#!/usr/bin/env node

const { Client } = require('pg');
require('dotenv').config();

const seedExistingDatabase = async () => {
  const client = new Client({
    host: process.env.DB_HOST || 'localhost',
    port: process.env.DB_PORT || 5432,
    database: process.env.DB_NAME || 'idee_db',
    user: process.env.DB_USER || 'postgres',
    password: process.env.DB_PASSWORD || '',
  });

  try {
    console.log('🌱 Seeding de la base de données existante...');
    await client.connect();
    console.log('✅ Connexion établie');

    // Vérifier les données existantes
    const ideasCount = await client.query('SELECT COUNT(*) FROM ideas');
    const usersCount = await client.query('SELECT COUNT(*) FROM users');
    
    console.log(`📊 État actuel : ${ideasCount.rows[0].count} idées, ${usersCount.rows[0].count} utilisateurs`);

    // Insérer des idées si la table est vide
    if (parseInt(ideasCount.rows[0].count) === 0) {
      console.log('💡 Insertion des idées...');
      
      const ideas = [
        {
          title: 'Service de location de plantes d\'intérieur',
          description: 'Créer un service de location de plantes d\'intérieur avec entretien inclus et rotation mensuelle',
          category: 'business',
          difficulty: 'Moyen',
          budget: 'Investissement',
          tags: ['plantes', 'location', 'entretien', 'décoration'],
          estimated_time: 120,
          estimated_cost: 50.00,
          language: 'fr',
          metadata: {
            season: 'all',
            ageGroup: 'adult',
            location: 'indoor',
            groupSize: 'individual'
          }
        },
        {
          title: 'Plateforme de troc local',
          description: 'Application mobile pour échanger des objets et services entre voisins',
          category: 'business',
          difficulty: 'Facile',
          budget: 'Peu cher',
          tags: ['troc', 'local', 'voisinage', 'échange'],
          estimated_time: 60,
          estimated_cost: 15.00,
          language: 'fr',
          metadata: {
            season: 'all',
            ageGroup: 'all',
            location: 'anywhere',
            groupSize: 'individual'
          }
        },
        {
          title: 'Autoportrait en 3 couleurs',
          description: 'Peindre un autoportrait en utilisant seulement 3 couleurs primaires',
          category: 'creativity',
          difficulty: 'Facile',
          budget: 'Gratuit',
          tags: ['peinture', 'autoportrait', 'couleurs', 'art'],
          estimated_time: 180,
          estimated_cost: 0.00,
          language: 'fr',
          metadata: {
            season: 'all',
            ageGroup: 'teen',
            location: 'indoor',
            groupSize: 'individual'
          }
        },
        {
          title: 'Sculpture en matériaux recyclés',
          description: 'Créer une sculpture d\'animal en utilisant uniquement des matériaux recyclés',
          category: 'creativity',
          difficulty: 'Moyen',
          budget: 'Gratuit',
          tags: ['sculpture', 'recyclage', 'animal', 'art'],
          estimated_time: 240,
          estimated_cost: 0.00,
          language: 'fr',
          metadata: {
            season: 'all',
            ageGroup: 'all',
            location: 'anywhere',
            groupSize: 'individual'
          }
        },
        {
          title: 'App traducteur d\'aboiements',
          description: 'Application qui traduit les aboiements de chiens en émotions humaines',
          category: 'technology',
          difficulty: 'Difficile',
          budget: 'Investissement',
          tags: ['app', 'chien', 'traduction', 'IA'],
          estimated_time: 480,
          estimated_cost: 200.00,
          language: 'fr',
          metadata: {
            season: 'all',
            ageGroup: 'adult',
            location: 'anywhere',
            groupSize: 'individual'
          }
        },
        {
          title: 'Assistant de jardinage IA',
          description: 'App qui identifie les plantes et donne des conseils d\'entretien',
          category: 'technology',
          difficulty: 'Moyen',
          budget: 'Peu cher',
          tags: ['app', 'jardinage', 'IA', 'plantes'],
          estimated_time: 360,
          estimated_cost: 25.00,
          language: 'fr',
          metadata: {
            season: 'spring',
            ageGroup: 'all',
            location: 'outdoor',
            groupSize: 'individual'
          }
        },
        {
          title: 'Collection de cartes postales vintage',
          description: 'Créer une collection de cartes postales anciennes de sa ville',
          category: 'hobbies',
          difficulty: 'Facile',
          budget: 'Peu cher',
          tags: ['collection', 'cartes postales', 'vintage', 'ville'],
          estimated_time: 30,
          estimated_cost: 10.00,
          language: 'fr',
          metadata: {
            season: 'all',
            ageGroup: 'all',
            location: 'anywhere',
            groupSize: 'individual'
          }
        },
        {
          title: 'Apprentissage de la calligraphie',
          description: 'Maîtriser l\'art de la calligraphie japonaise ou arabe',
          category: 'hobbies',
          difficulty: 'Moyen',
          budget: 'Peu cher',
          tags: ['calligraphie', 'japonais', 'arabe', 'art'],
          estimated_time: 90,
          estimated_cost: 20.00,
          language: 'fr',
          metadata: {
            season: 'all',
            ageGroup: 'teen',
            location: 'indoor',
            groupSize: 'individual'
          }
        },
        {
          title: 'Tacos fusion franco-japonais',
          description: 'Créer des tacos avec wasabi, fromage français et saumon fumé',
          category: 'cooking',
          difficulty: 'Facile',
          budget: 'Peu cher',
          tags: ['tacos', 'fusion', 'français', 'japonais'],
          estimated_time: 45,
          estimated_cost: 12.00,
          language: 'fr',
          metadata: {
            season: 'all',
            ageGroup: 'adult',
            location: 'indoor',
            groupSize: 'individual'
          }
        },
        {
          title: 'Pâtisserie moléculaire',
          description: 'Expérimenter avec la cuisine moléculaire pour créer des desserts uniques',
          category: 'cooking',
          difficulty: 'Difficile',
          budget: 'Investissement',
          tags: ['pâtisserie', 'moléculaire', 'dessert', 'expérimental'],
          estimated_time: 300,
          estimated_cost: 80.00,
          language: 'fr',
          metadata: {
            season: 'all',
            ageGroup: 'adult',
            location: 'indoor',
            groupSize: 'individual'
          }
        }
      ];

      for (const idea of ideas) {
        // Générer un UUID pour l'idée
        const { v4: uuidv4 } = require('uuid');
        const ideaId = uuidv4();
        
        await client.query(`
          INSERT INTO ideas (
            id, title, description, category, difficulty, budget, 
            tags, estimated_time, estimated_cost, language, metadata,
            is_public, is_featured, is_approved, view_count, like_count,
            favorite_count, share_count, rating, rating_count,
            created_at, updated_at
          ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14, $15, $16, $17, $18, $19, $20, NOW(), NOW())
        `, [
          ideaId,
          idea.title,
          idea.description,
          idea.category,
          idea.difficulty,
          idea.budget,
          idea.tags,
          idea.estimated_time,
          idea.estimated_cost,
          idea.language,
          JSON.stringify(idea.metadata),
          true, // is_public
          false, // is_featured
          true, // is_approved
          0, // view_count
          0, // like_count
          0, // favorite_count
          0, // share_count
          0, // rating
          0 // rating_count
        ]);
      }

      console.log(`✅ ${ideas.length} idées insérées`);
    } else {
      console.log('⚠️  Des idées existent déjà, pas d\'insertion');
    }

    // Vérifier les utilisateurs
    if (parseInt(usersCount.rows[0].count) === 0) {
      console.log('👤 Insertion d\'un utilisateur de test...');
      
      const bcrypt = require('bcryptjs');
      const hashedPassword = await bcrypt.hash('password123', 12);
      
      await client.query(`
        INSERT INTO users (
          username, email, password, first_name, last_name,
          is_verified, is_active, login_count, role, preferences,
          created_at, updated_at
        ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, NOW(), NOW())
      `, [
        'testuser',
        'test@example.com',
        hashedPassword,
        'Test',
        'User',
        true, // is_verified
        true, // is_active
        0, // login_count
        'user', // role
        JSON.stringify({
          theme: 'light',
          budget: 'all',
          language: 'fr',
          categories: [],
          difficulty: 'all',
          notifications: {
            push: true,
            email: true,
            weeklyDigest: true
          }
        })
      ]);

      console.log('✅ Utilisateur de test créé');
    } else {
      console.log('⚠️  Des utilisateurs existent déjà, pas d\'insertion');
    }

    // Statistiques finales
    const finalIdeasCount = await client.query('SELECT COUNT(*) FROM ideas');
    const finalUsersCount = await client.query('SELECT COUNT(*) FROM users');
    
    console.log('\n🎉 Seeding terminé !');
    console.log(`📊 Résultat final :`);
    console.log(`   - ${finalIdeasCount.rows[0].count} idées`);
    console.log(`   - ${finalUsersCount.rows[0].count} utilisateurs`);

  } catch (error) {
    console.error('❌ Erreur lors du seeding:', error);
    throw error;
  } finally {
    await client.end();
  }
};

// Exécuter le seeding
seedExistingDatabase()
  .then(() => {
    console.log('✅ Seeding terminé avec succès');
    process.exit(0);
  })
  .catch((error) => {
    console.error('❌ Erreur lors du seeding:', error);
    process.exit(1);
  });
