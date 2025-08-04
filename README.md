# FastCleaning Mobile App

Application mobile Flutter pour la gestion intelligente des déchets - FastCleaning.

## 📱 Fonctionnalités

### 🔐 Authentification
- Connexion/Inscription avec JWT
- Gestion des rôles (CLIENT, AGENT, ADMIN)
- Stockage sécurisé des tokens
- Validation des sessions

### 👤 Interface Client
- **Tableau de bord** : Vue d'ensemble des activités
- **Carte interactive** : Localisation des points de collecte
- **Historique** : Suivi des collectes effectuées
- **Profil** : Gestion des informations personnelles
- **Abonnement** : S'abonner à des collectes

### 🚛 Interface Agent
- **Tableau de bord** : Statistiques et tâches en cours
- **Tournées** : Gestion des itinéraires de collecte
- **Collectes** : Validation et suivi des collectes
- **Profil** : Statistiques de performance

### 🔔 Notifications
- Notifications push Firebase
- Notifications locales
- Gestion des préférences

## 🏗️ Architecture

```
lib/
├── constants/           # Constantes de l'application
├── models/             # Modèles de données
├── services/           # Services API et authentification
├── providers/          # Gestion d'état (Provider)
├── screens/            # Écrans de l'application
│   ├── auth/          # Écrans d'authentification
│   ├── client/        # Interface client
│   └── agent/         # Interface agent
├── widgets/            # Widgets personnalisés
└── utils/             # Utilitaires
```

## 🛠️ Technologies Utilisées

- **Flutter** : Framework de développement
- **Provider** : Gestion d'état
- **Dio** : Client HTTP
- **JWT Decoder** : Gestion des tokens
- **Google Fonts** : Typographie
- **Firebase** : Notifications push
- **Google Maps** : Cartographie
- **Shared Preferences** : Stockage local

## 📦 Installation

### Prérequis
- Flutter SDK (version 3.2.3+)
- Dart SDK
- Android Studio / VS Code
- Émulateur Android/iOS ou appareil physique

### Étapes d'installation

1. **Cloner le projet**
```bash
git clone <repository-url>
cd fastcleaning_mobile
```

2. **Installer les dépendances**
```bash
flutter pub get
```

3. **Configuration Firebase** (optionnel)
```bash
# Ajouter le fichier google-services.json (Android)
# Ajouter le fichier GoogleService-Info.plist (iOS)
```

4. **Lancer l'application**
```bash
flutter run
```

## 🔧 Configuration

### Variables d'environnement
Modifiez `lib/constants/app_constants.dart` pour configurer :
- URL de l'API backend
- Clés Firebase
- Configuration des couleurs

### API Backend
L'application se connecte à l'API Spring Boot FastCleaning :
- Base URL : `http://localhost:8080/api`
- Authentification : JWT Bearer Token
- Endpoints : `/auth`, `/collectes`, `/points-collecte`, etc.

## 📱 Écrans Principaux

### Authentification
- **Login** : Connexion avec email/mot de passe
- **Register** : Inscription de nouveaux utilisateurs

### Interface Client
- **Dashboard** : Vue d'ensemble avec statistiques
- **Map** : Carte des points de collecte
- **History** : Historique des collectes
- **Profile** : Gestion du profil utilisateur

### Interface Agent
- **Dashboard** : Statistiques et tâches du jour
- **Tournées** : Gestion des itinéraires
- **Collectes** : Validation des collectes
- **Profile** : Profil agent avec statistiques

## 🔐 Sécurité

- **JWT Tokens** : Authentification sécurisée
- **Secure Storage** : Stockage sécurisé des tokens
- **HTTPS** : Communication chiffrée avec l'API
- **Validation** : Validation des données côté client

## 📊 Gestion d'État

L'application utilise **Provider** pour la gestion d'état :

```dart
// Exemple d'utilisation
Consumer<AuthProvider>(
  builder: (context, authProvider, child) {
    return Text('Bonjour ${authProvider.user?.nom}');
  },
)
```

## 🎨 Design System

- **Couleurs** : Palette verte écologique
- **Typographie** : Google Fonts Poppins
- **Composants** : Widgets personnalisés réutilisables
- **Responsive** : Adaptation mobile-first

## 🚀 Déploiement

### Android
```bash
flutter build apk --release
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

## 📝 TODO

- [ ] Intégration Google Maps
- [ ] Notifications Firebase
- [ ] Mode hors ligne
- [ ] Tests unitaires
- [ ] Tests d'intégration
- [ ] Documentation API
- [ ] Optimisation des performances

## 🤝 Contribution

1. Fork le projet
2. Créer une branche feature (`git checkout -b feature/AmazingFeature`)
3. Commit les changements (`git commit -m 'Add AmazingFeature'`)
4. Push vers la branche (`git push origin feature/AmazingFeature`)
5. Ouvrir une Pull Request

## 📄 Licence

Ce projet est sous licence MIT. Voir le fichier `LICENSE` pour plus de détails.

## 📞 Support

Pour toute question ou problème :
- Créer une issue sur GitHub
- Contacter l'équipe de développement

---

**FastCleaning Mobile** - Gestion intelligente des déchets 🗑️♻️
