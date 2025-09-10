const { Category, Idea, User, sequelize } = require('../models');

const seedDatabase = async () => {
  try {
    console.log('🌱 Début du seeding de la base de données...');
    
    // Vérifier si les données existent déjà
    const existingCategories = await Category.count();
    if (existingCategories > 0) {
      console.log('⚠️  Des catégories existent déjà. Voulez-vous continuer ? (Ctrl+C pour annuler)');
      await new Promise(resolve => setTimeout(resolve, 3000));
    }
    
    // === CRÉER LES CATÉGORIES ===
    console.log('📂 Création des catégories...');
    
    const categories = [
      {
        name: 'business',
        displayName: 'Business/Startup',
        icon: 'business',
        color: '#2196F3',
        description: 'Idées d\'entreprise et modèles économiques',
        sortOrder: 1,
      },
      {
        name: 'creativity',
        displayName: 'Créativité/Art',
        icon: 'palette',
        color: '#E91E63',
        description: 'Projets artistiques et créatifs',
        sortOrder: 2,
      },
      {
        name: 'technology',
        displayName: 'Technologie',
        icon: 'computer',
        color: '#9C27B0',
        description: 'Apps, sites web et gadgets innovants',
        sortOrder: 3,
      },
      {
        name: 'hobbies',
        displayName: 'Loisirs/Hobbies',
        icon: 'sports_esports',
        color: '#FF9800',
        description: 'Activités weekend et nouveaux hobbies',
        sortOrder: 4,
      },
      {
        name: 'cooking',
        displayName: 'Cuisine',
        icon: 'restaurant',
        color: '#4CAF50',
        description: 'Recettes créatives et fusion culinaire',
        sortOrder: 5,
      },
      {
        name: 'travel',
        displayName: 'Voyage',
        icon: 'flight',
        color: '#00BCD4',
        description: 'Destinations et activités locales',
        sortOrder: 6,
      },
      {
        name: 'fitness',
        displayName: 'Fitness/Sport',
        icon: 'fitness_center',
        color: '#FF5722',
        description: 'Exercices originaux et défis sportifs',
        sortOrder: 7,
      },
      {
        name: 'diy',
        displayName: 'DIY/Bricolage',
        icon: 'build',
        color: '#795548',
        description: 'Projets maison et upcycling',
        sortOrder: 8,
      },
      {
        name: 'social',
        displayName: 'Social/Events',
        icon: 'people',
        color: '#607D8B',
        description: 'Idées de soirées et activités de groupe',
        sortOrder: 9,
      },
      {
        name: 'education',
        displayName: 'Éducation',
        icon: 'school',
        color: '#3F51B5',
        description: 'Méthodes d\'apprentissage et projets étudiants',
        sortOrder: 10,
      },
    ];
    
    for (const categoryData of categories) {
      await Category.findOrCreate({
        where: { name: categoryData.name },
        defaults: categoryData,
      });
    }
    
    console.log(`✅ ${categories.length} catégories créées/vérifiées`);
    
    // === CRÉER LES IDÉES ===
    console.log('💡 Création des idées...');
    
    const ideas = [
      // Business/Startup
      {
        title: 'Service de location de plantes d\'intérieur',
        description: 'Créer un service de location de plantes d\'intérieur avec entretien inclus et rotation mensuelle',
        category: 'business',
        difficulty: 'Moyen',
        budget: 'Investissement',
        tags: ['plantes', 'location', 'entretien', 'décoration'],
      },
      {
        title: 'Plateforme de troc local',
        description: 'Application mobile pour échanger des objets et services entre voisins',
        category: 'business',
        difficulty: 'Facile',
        budget: 'Peu cher',
        tags: ['troc', 'local', 'voisinage', 'échange'],
      },
      {
        title: 'Service de préparation de repas healthy',
        description: 'Livraison de repas équilibrés préparés par des nutritionnistes',
        category: 'business',
        difficulty: 'Difficile',
        budget: 'Investissement',
        tags: ['repas', 'healthy', 'nutrition', 'livraison'],
      },
      {
        title: 'Coaching en minimalisme digital',
        description: 'Aider les entreprises à réduire leur empreinte numérique et optimiser leurs outils',
        category: 'business',
        difficulty: 'Moyen',
        budget: 'Peu cher',
        tags: ['minimalisme', 'digital', 'coaching', 'optimisation'],
      },
      
      // Créativité/Art
      {
        title: 'Autoportrait en 3 couleurs',
        description: 'Peindre un autoportrait en utilisant seulement 3 couleurs primaires',
        category: 'creativity',
        difficulty: 'Facile',
        budget: 'Gratuit',
        tags: ['peinture', 'autoportrait', 'couleurs', 'art'],
      },
      {
        title: 'Sculpture en matériaux recyclés',
        description: 'Créer une sculpture d\'animal en utilisant uniquement des matériaux recyclés',
        category: 'creativity',
        difficulty: 'Moyen',
        budget: 'Gratuit',
        tags: ['sculpture', 'recyclage', 'animal', 'art'],
      },
      {
        title: 'Photographie urbaine abstraite',
        description: 'Série de photos mettant en valeur les formes géométriques de la ville',
        category: 'creativity',
        difficulty: 'Facile',
        budget: 'Gratuit',
        tags: ['photographie', 'urbain', 'abstrait', 'géométrie'],
      },
      {
        title: 'Création d\'un journal artistique',
        description: 'Tenir un journal quotidien avec des dessins, collages et réflexions créatives',
        category: 'creativity',
        difficulty: 'Facile',
        budget: 'Peu cher',
        tags: ['journal', 'dessin', 'collage', 'quotidien'],
      },
      
      // Technologie
      {
        title: 'App traducteur d\'aboiements',
        description: 'Application qui traduit les aboiements de chiens en émotions humaines',
        category: 'technology',
        difficulty: 'Difficile',
        budget: 'Investissement',
        tags: ['app', 'chien', 'traduction', 'IA'],
      },
      {
        title: 'Assistant de jardinage IA',
        description: 'App qui identifie les plantes et donne des conseils d\'entretien',
        category: 'technology',
        difficulty: 'Moyen',
        budget: 'Peu cher',
        tags: ['app', 'jardinage', 'IA', 'plantes'],
      },
      {
        title: 'Plateforme de micro-learning',
        description: 'App pour apprendre des compétences en sessions de 5 minutes',
        category: 'technology',
        difficulty: 'Moyen',
        budget: 'Investissement',
        tags: ['app', 'apprentissage', 'micro-learning', 'compétences'],
      },
      {
        title: 'Système de domotique DIY',
        description: 'Créer un système de domotique maison avec Arduino et capteurs',
        category: 'technology',
        difficulty: 'Difficile',
        budget: 'Peu cher',
        tags: ['domotique', 'Arduino', 'capteurs', 'DIY'],
      },
      
      // Loisirs/Hobbies
      {
        title: 'Collection de cartes postales vintage',
        description: 'Créer une collection de cartes postales anciennes de sa ville',
        category: 'hobbies',
        difficulty: 'Facile',
        budget: 'Peu cher',
        tags: ['collection', 'cartes postales', 'vintage', 'ville'],
      },
      {
        title: 'Apprentissage de la calligraphie',
        description: 'Maîtriser l\'art de la calligraphie japonaise ou arabe',
        category: 'hobbies',
        difficulty: 'Moyen',
        budget: 'Peu cher',
        tags: ['calligraphie', 'japonais', 'arabe', 'art'],
      },
      {
        title: 'Création de podcasts thématiques',
        description: 'Lancer un podcast sur un sujet passion avec des invités experts',
        category: 'hobbies',
        difficulty: 'Moyen',
        budget: 'Peu cher',
        tags: ['podcast', 'thématique', 'invités', 'expert'],
      },
      {
        title: 'Apprentissage du jonglage',
        description: 'Maîtriser le jonglage avec 3, 4 puis 5 balles',
        category: 'hobbies',
        difficulty: 'Moyen',
        budget: 'Peu cher',
        tags: ['jonglage', 'balles', 'coordination', 'cirque'],
      },
      
      // Cuisine
      {
        title: 'Tacos fusion franco-japonais',
        description: 'Créer des tacos avec wasabi, fromage français et saumon fumé',
        category: 'cooking',
        difficulty: 'Facile',
        budget: 'Peu cher',
        tags: ['tacos', 'fusion', 'français', 'japonais'],
      },
      {
        title: 'Pâtisserie moléculaire',
        description: 'Expérimenter avec la cuisine moléculaire pour créer des desserts uniques',
        category: 'cooking',
        difficulty: 'Difficile',
        budget: 'Investissement',
        tags: ['pâtisserie', 'moléculaire', 'dessert', 'expérimental'],
      },
      {
        title: 'Menu de saison local',
        description: 'Créer un menu complet avec uniquement des produits locaux de saison',
        category: 'cooking',
        difficulty: 'Moyen',
        budget: 'Peu cher',
        tags: ['menu', 'saison', 'local', 'produits'],
      },
      {
        title: 'Fermentation de légumes',
        description: 'Apprendre à fermenter des légumes pour créer des probiotiques naturels',
        category: 'cooking',
        difficulty: 'Facile',
        budget: 'Gratuit',
        tags: ['fermentation', 'légumes', 'probiotiques', 'naturel'],
      },
      
      // Voyage
      {
        title: 'Weekend dans un village voisin',
        description: 'Explorer un village à moins de 50km de chez soi comme un touriste',
        category: 'travel',
        difficulty: 'Facile',
        budget: 'Peu cher',
        tags: ['weekend', 'village', 'local', 'tourisme'],
      },
      {
        title: 'Road trip culinaire',
        description: 'Parcourir sa région en goûtant les spécialités locales',
        category: 'travel',
        difficulty: 'Moyen',
        budget: 'Peu cher',
        tags: ['road trip', 'culinaire', 'région', 'spécialités'],
      },
      {
        title: 'Voyage en mode minimaliste',
        description: 'Partir avec seulement un sac à dos de 10kg pour une semaine',
        category: 'travel',
        difficulty: 'Moyen',
        budget: 'Peu cher',
        tags: ['voyage', 'minimaliste', 'sac à dos', 'léger'],
      },
      {
        title: 'Exploration urbaine de nuit',
        description: 'Découvrir sa ville la nuit avec un appareil photo et un ami',
        category: 'travel',
        difficulty: 'Facile',
        budget: 'Gratuit',
        tags: ['urbain', 'nuit', 'photo', 'découverte'],
      },
      
      // Fitness/Sport
      {
        title: 'Défi 30 jours de yoga',
        description: 'Pratiquer le yoga tous les jours pendant 30 jours avec des vidéos YouTube',
        category: 'fitness',
        difficulty: 'Facile',
        budget: 'Gratuit',
        tags: ['yoga', 'défi', '30 jours', 'quotidien'],
      },
      {
        title: 'Entraînement en escaliers',
        description: 'Monter et descendre les escaliers de son immeuble pendant 30 minutes',
        category: 'fitness',
        difficulty: 'Facile',
        budget: 'Gratuit',
        tags: ['escaliers', 'cardio', 'immeuble', '30 minutes'],
      },
      {
        title: 'Sport urbain créatif',
        description: 'Inventer un nouveau sport utilisant les éléments urbains de sa ville',
        category: 'fitness',
        difficulty: 'Moyen',
        budget: 'Gratuit',
        tags: ['sport', 'urbain', 'créatif', 'invention'],
      },
      {
        title: 'Marche méditative quotidienne',
        description: 'Marcher 30 minutes par jour en pleine conscience dans un parc',
        category: 'fitness',
        difficulty: 'Facile',
        budget: 'Gratuit',
        tags: ['marche', 'méditation', 'quotidien', 'parc'],
      },
      
      // DIY/Bricolage
      {
        title: 'Mobilier en palettes',
        description: 'Créer une table basse ou des étagères avec des palettes recyclées',
        category: 'diy',
        difficulty: 'Moyen',
        budget: 'Gratuit',
        tags: ['mobilier', 'palettes', 'recyclage', 'table'],
      },
      {
        title: 'Jardin vertical d\'intérieur',
        description: 'Créer un système de jardinage vertical avec des bouteilles recyclées',
        category: 'diy',
        difficulty: 'Facile',
        budget: 'Gratuit',
        tags: ['jardin', 'vertical', 'intérieur', 'bouteilles'],
      },
      {
        title: 'Lampes en matériaux naturels',
        description: 'Fabriquer des lampes avec du bois flotté et des LED',
        category: 'diy',
        difficulty: 'Moyen',
        budget: 'Peu cher',
        tags: ['lampes', 'bois', 'LED', 'naturel'],
      },
      {
        title: 'Rangement mural modulaire',
        description: 'Créer un système de rangement mural modulaire avec des planches',
        category: 'diy',
        difficulty: 'Moyen',
        budget: 'Peu cher',
        tags: ['rangement', 'mural', 'modulaire', 'planches'],
      },
      
      // Social/Events
      {
        title: 'Soirée à thème culinaire',
        description: 'Organiser une soirée où chaque invité apporte un plat d\'un pays différent',
        category: 'social',
        difficulty: 'Facile',
        budget: 'Peu cher',
        tags: ['soirée', 'thème', 'culinaire', 'international'],
      },
      {
        title: 'Club de lecture en ligne',
        description: 'Créer un groupe de lecture virtuel avec des amis éloignés',
        category: 'social',
        difficulty: 'Facile',
        budget: 'Gratuit',
        tags: ['lecture', 'club', 'en ligne', 'virtuel'],
      },
      {
        title: 'Jeu de piste urbain',
        description: 'Organiser un jeu de piste dans sa ville avec des énigmes et des défis',
        category: 'social',
        difficulty: 'Moyen',
        budget: 'Gratuit',
        tags: ['jeu', 'piste', 'urbain', 'énigmes'],
      },
      {
        title: 'Soirée jeux de société',
        description: 'Organiser une soirée jeux de société avec des amis et de la nourriture',
        category: 'social',
        difficulty: 'Facile',
        budget: 'Peu cher',
        tags: ['jeux', 'société', 'soirée', 'amis'],
      },
      
      // Éducation
      {
        title: 'Apprentissage d\'une langue rare',
        description: 'Apprendre une langue rare comme le finnois ou le hongrois',
        category: 'education',
        difficulty: 'Difficile',
        budget: 'Peu cher',
        tags: ['langue', 'rare', 'finnois', 'hongrois'],
      },
      {
        title: 'Cours de philosophie en ligne',
        description: 'Suivre un MOOC sur la philosophie antique et organiser des discussions',
        category: 'education',
        difficulty: 'Moyen',
        budget: 'Gratuit',
        tags: ['philosophie', 'MOOC', 'antique', 'discussion'],
      },
      {
        title: 'Projet de recherche personnel',
        description: 'Conduire une mini-recherche sur un sujet qui passionne',
        category: 'education',
        difficulty: 'Moyen',
        budget: 'Peu cher',
        tags: ['recherche', 'personnel', 'passion', 'mini'],
      },
      {
        title: 'Apprentissage du code créatif',
        description: 'Apprendre à programmer des œuvres d\'art génératives avec Processing',
        category: 'education',
        difficulty: 'Moyen',
        budget: 'Gratuit',
        tags: ['code', 'créatif', 'art', 'Processing'],
      },
    ];
    
    // Créer les idées
    for (const ideaData of ideas) {
      await Idea.findOrCreate({
        where: { 
          title: ideaData.title,
          description: ideaData.description,
        },
        defaults: ideaData,
      });
    }
    
    console.log(`✅ ${ideas.length} idées créées/vérifiées`);
    
    // === CRÉER UN UTILISATEUR DE TEST ===
    console.log('👤 Création d\'un utilisateur de test...');
    
    const testUser = await User.findOrCreate({
      where: { email: 'test@example.com' },
      defaults: {
        username: 'testuser',
        email: 'test@example.com',
        password: 'password123',
        firstName: 'Test',
        lastName: 'User',
        isVerified: true,
      },
    });
    
    console.log('✅ Utilisateur de test créé/vérifié');
    
    // === STATISTIQUES FINALES ===
    const totalCategories = await Category.count();
    const totalIdeas = await Idea.count();
    const totalUsers = await User.count();
    
    console.log('\n🎉 Seeding terminé avec succès !');
    console.log(`📊 Statistiques:`);
    console.log(`   - ${totalCategories} catégories`);
    console.log(`   - ${totalIdeas} idées`);
    console.log(`   - ${totalUsers} utilisateurs`);
    
  } catch (error) {
    console.error('❌ Erreur lors du seeding:', error);
    throw error;
  }
};

// Exécuter le seeding si le script est appelé directement
if (require.main === module) {
  seedDatabase()
    .then(() => {
      console.log('✅ Seeding terminé');
      process.exit(0);
    })
    .catch((error) => {
      console.error('❌ Erreur lors du seeding:', error);
      process.exit(1);
    });
}

module.exports = seedDatabase;
