const express = require('express');
const app = express();
const PORT = 3001;

app.get('/', (req, res) => {
  res.json({
    message: 'API Idée - Générateur d\'idées créatives',
    version: 'v1',
    status: 'online',
    timestamp: new Date().toISOString()
  });
});

app.get('/api/ideas', (req, res) => {
  res.json({
    success: true,
    data: [
      {
        id: '1',
        title: 'Service de location de plantes',
        description: 'Créer un service de location de plantes d\'intérieur',
        category: 'business',
        difficulty: 'Moyen',
        budget: 'Investissement'
      }
    ],
    count: 1
  });
});

app.listen(PORT, () => {
  console.log(`🚀 Serveur démarré sur le port ${PORT}`);
  console.log(`📱 API disponible sur http://localhost:${PORT}`);
});
