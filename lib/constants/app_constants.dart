class AppConstants {
  // API Configuration
  static const String baseUrl = 'http://192.200.200.127:8080/api';
  static const String authEndpoint = '/auth';
  static const String collectesEndpoint = '/collectes';
  static const String pointsCollecteEndpoint = '/points-collecte';
  static const String tourneesEndpoint = '/tournees';
  static const String utilisateursEndpoint = '/utilisateurs';
  static const String notificationsEndpoint = '/notifications';
  static const String signalementsEndpoint = '/reclamations';
  static const String filesEndpoint = '/files';
  
  // Storage Keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';
  static const String roleKey = 'user_role';
  static const String fcmTokenKey = 'fcm_token';
  
  // User Roles
  static const String roleAdmin = 'ADMIN';
  static const String roleAgent = 'AGENT';
  static const String roleClient = 'CLIENT';
  
  // App Colors
  static const int primaryColor = 0xFF2E7D32; // Green
  static const int secondaryColor = 0xFF4CAF50;
  static const int accentColor = 0xFF81C784;
  static const int backgroundColor = 0xFFF5F5F5;
  static const int errorColor = 0xFFD32F2F;
  static const int warningColor = 0xFFFFA000;
  static const int successColor = 0xFF388E3C;
  
  // App Text
  static const String appName = 'FastCleaning';
  static const String appVersion = '1.0.0';
  
  // Error Messages
  static const String networkError = 'Erreur de connexion réseau';
  static const String serverError = 'Erreur du serveur';
  static const String authError = 'Erreur d\'authentification';
  static const String unknownError = 'Erreur inconnue';
  
  // Success Messages
  static const String loginSuccess = 'Connexion réussie';
  static const String logoutSuccess = 'Déconnexion réussie';
  static const String dataSaved = 'Données sauvegardées';
  static const String operationSuccess = 'Opération réussie';
  
  // Validation Messages
  static const String usernameRequired = 'Nom d\'utilisateur requis';
  static const String passwordRequired = 'Mot de passe requis';
  static const String passwordTooShort = 'Mot de passe trop court';
  
  // Status Messages
  static const String loading = 'Chargement...';
  static const String noData = 'Aucune donnée disponible';
  static const String retry = 'Réessayer';
  
  // Notification Types
  static const String notificationTypeCollecte = 'collecte';
  static const String notificationTypeTournee = 'tournee';
  static const String notificationTypeGeneral = 'general';
  
  // Map Configuration
  static const double defaultZoom = 15.0;
  static const double maxZoom = 18.0;
  static const double minZoom = 10.0;
  
  // Timeouts
  static const int connectionTimeout = 30000; // 30 seconds
  static const int receiveTimeout = 30000; // 30 seconds
  
  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;
  
  // File Upload
  static const int maxFileSize = 10485760; // 10MB
  static const List<String> allowedImageTypes = ['image/jpeg', 'image/png', 'image/gif'];
  
  // Cache Configuration
  static const int cacheTimeout = 300000; // 5 minutes
} 