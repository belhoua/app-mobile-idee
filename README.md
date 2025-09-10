# 🎯 Idée - Générateur d'idées créatives

Une application Flutter moderne et intuitive qui génère des idées créatives dans tous les domaines. Parfait pour stimuler la créativité et découvrir de nouveaux projets passionnants !

## ✨ Fonctionnalités principales

### 🎨 Interface moderne
- **Design Material Design 3** avec thème sombre/clair
- **Animations fluides** et micro-interactions
- **Interface responsive** pour mobile, tablet et desktop
- **Palette de couleurs moderne** (bleu/violet/orange)

### 🚀 Générateur d'idées
- **Génération aléatoire** d'idées créatives
- **Filtrage par catégorie** (Business, Créativité, Tech, etc.)
- **Filtres avancés** par difficulté et budget
- **Animation de génération** style "slot machine"

### 📚 10 catégories d'idées
1. **Business/Startup** - Idées d'entreprise et modèles économiques
2. **Créativité/Art** - Projets artistiques et créatifs
3. **Technologie** - Apps, sites web et gadgets innovants
4. **Loisirs/Hobbies** - Activités weekend et nouveaux hobbies
5. **Cuisine** - Recettes créatives et fusion culinaire
6. **Voyage** - Destinations et activités locales
7. **Fitness/Sport** - Exercices originaux et défis sportifs
8. **DIY/Bricolage** - Projets maison et upcycling
9. **Social/Events** - Idées de soirées et activités de groupe
10. **Éducation** - Méthodes d'apprentissage et projets étudiants

### 💾 Fonctionnalités avancées
- **Système de favoris** avec base de données locale
- **Historique des idées** générées
- **Partage d'idées** (à implémenter)
- **Mode hors-ligne** complet
- **Filtres par difficulté** (Facile/Moyen/Difficile)
- **Filtres par budget** (Gratuit/Peu cher/Investissement)

## 🛠️ Installation

### Prérequis
- Flutter SDK (version 3.8.1 ou supérieure)
- Dart SDK
- Un émulateur ou appareil connecté

### Étapes d'installation

1. **Cloner le projet**
```bash
git clone <repository-url>
cd idee_app
```

2. **Installer les dépendances**
```bash
flutter pub get
```

3. **Lancer l'application**
```bash
flutter run
```

## 📱 Utilisation

### Écran d'accueil
- **Bouton principal** : Génère une idée aléatoire
- **Grille de catégories** : Sélectionnez une catégorie pour générer une idée spécifique
- **Bouton favoris** : Accédez à vos idées sauvegardées

### Écran des catégories
- **Filtres** : Sélectionnez difficulté et budget
- **Grille complète** : Toutes les catégories disponibles
- **Génération avec filtres** : Idées personnalisées selon vos critères

### Écran des favoris
- **Liste des favoris** : Toutes vos idées sauvegardées
- **Actions** : Like, partage, suppression
- **Gestion** : Supprimer tous les favoris

## 🏗️ Architecture technique

```
lib/
├── main.dart                 # Point d'entrée de l'app
├── models/
│   ├── idea.dart            # Modèle de données pour les idées
│   └── category.dart        # Modèle de données pour les catégories
├── screens/
│   ├── home_screen.dart     # Écran d'accueil
│   ├── category_screen.dart # Écran des catégories
│   └── favorites_screen.dart # Écran des favoris
├── widgets/
│   ├── custom_button.dart   # Boutons personnalisés
│   ├── category_tile.dart   # Tuiles de catégories
│   └── idea_card.dart       # Cartes d'idées
├── services/
│   ├── idea_service.dart    # Service de génération d'idées
│   └── database_service.dart # Service de base de données
└── utils/
    ├── constants.dart        # Constantes de l'app
    └── themes.dart          # Thèmes et styles
```

## 🎨 Design System

### Couleurs principales
- **Primary** : `#6C63FF` (Violet moderne)
- **Secondary** : `#03DAC6` (Cyan)
- **Accent** : `#FF6B6B` (Corail)

### Typographie
- **Police principale** : Poppins
- **Hiérarchie** : Headline, Title, Body, Caption

### Composants
- **Boutons** : Gradient, Outline, Icon
- **Cartes** : Avec ombres et animations
- **Chips** : Pour les filtres et tags

## 📊 Base de données

L'application utilise **SQLite** pour la persistance locale :
- **Table ideas** : Stockage des idées et favoris
- **Champs** : id, title, description, category, difficulty, budget, isFavorite, createdAt

## 🚀 Fonctionnalités à venir

- [ ] **Partage social** : Intégration avec les réseaux sociaux
- [ ] **Mode collaboratif** : Partage d'idées entre utilisateurs
- [ ] **Notifications** : Rappels pour les idées favorites
- [ ] **Export PDF** : Génération de documents avec les idées
- [ ] **Mode offline** : Synchronisation quand la connexion revient
- [ ] **Thèmes personnalisés** : Choix de couleurs personnalisées
- [ ] **Statistiques** : Graphiques d'utilisation et préférences

## 🤝 Contribution

Les contributions sont les bienvenues ! Voici comment contribuer :

1. **Fork** le projet
2. **Créez** une branche pour votre fonctionnalité
3. **Commitez** vos changements
4. **Poussez** vers la branche
5. **Ouvrez** une Pull Request

## 📄 Licence

Ce projet est sous licence MIT. Voir le fichier `LICENSE` pour plus de détails.

## 🙏 Remerciements

- **Flutter Team** pour le framework exceptionnel
- **Material Design** pour les guidelines de design
- **Communauté Flutter** pour l'inspiration et le support

---

**Développé avec ❤️ et Flutter**
