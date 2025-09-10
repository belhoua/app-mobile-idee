#!/usr/bin/env node

const http = require('http');

const testApi = async () => {
  const baseUrl = 'http://localhost:3000';
  
  console.log('🧪 Test de l\'API...\n');
  
  const tests = [
    {
      name: 'Test de base - Health check',
      url: '/',
      method: 'GET',
    },
    {
      name: 'Test des catégories',
      url: '/api/categories',
      method: 'GET',
    },
    {
      name: 'Test des idées',
      url: '/api/ideas',
      method: 'GET',
    },
    {
      name: 'Test idée aléatoire',
      url: '/api/ideas/random',
      method: 'GET',
    },
    {
      name: 'Test recherche d\'idées',
      url: '/api/ideas/search?q=créativité',
      method: 'GET',
    },
    {
      name: 'Test idées par catégorie',
      url: '/api/ideas/category/business',
      method: 'GET',
    },
    {
      name: 'Test des favoris',
      url: '/api/favorites',
      method: 'GET',
    },
    {
      name: 'Test des statistiques',
      url: '/api/analytics/stats',
      method: 'GET',
    },
  ];
  
  for (const test of tests) {
    try {
      console.log(`🔍 ${test.name}...`);
      
      const response = await makeRequest(`${baseUrl}${test.url}`, test.method);
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        console.log(`   ✅ Succès (${response.statusCode})`);
        if (response.data) {
          console.log(`   📊 Données: ${JSON.stringify(response.data).substring(0, 100)}...`);
        }
      } else {
        console.log(`   ❌ Erreur (${response.statusCode}): ${response.data?.error || 'Erreur inconnue'}`);
      }
    } catch (error) {
      console.log(`   ❌ Erreur: ${error.message}`);
    }
    console.log('');
  }
  
  console.log('🎉 Tests terminés !');
};

const makeRequest = (url, method = 'GET') => {
  return new Promise((resolve, reject) => {
    const options = {
      method,
      headers: {
        'Content-Type': 'application/json',
      },
    };
    
    const req = http.request(url, options, (res) => {
      let data = '';
      
      res.on('data', (chunk) => {
        data += chunk;
      });
      
      res.on('end', () => {
        try {
          const jsonData = data ? JSON.parse(data) : null;
          resolve({
            statusCode: res.statusCode,
            data: jsonData,
          });
        } catch (e) {
          resolve({
            statusCode: res.statusCode,
            data: data,
          });
        }
      });
    });
    
    req.on('error', (error) => {
      reject(error);
    });
    
    req.end();
  });
};

// Exécuter les tests
testApi().catch(console.error);
