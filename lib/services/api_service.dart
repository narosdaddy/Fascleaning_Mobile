import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/app_constants.dart';
import '../models/user.dart';
import '../models/point_collecte.dart';
import '../models/collecte.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  late Dio _dio;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  void initialize() {
    _dio = Dio(BaseOptions(
      baseUrl: AppConstants.baseUrl,
      connectTimeout: Duration(milliseconds: AppConstants.connectionTimeout),
      receiveTimeout: Duration(milliseconds: AppConstants.receiveTimeout),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    // Add interceptors for authentication
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _storage.read(key: AppConstants.tokenKey);
        print('🔐 Token trouvé: ${token != null ? "OUI" : "NON"}');
        print('🔗 URL de la requête: ${options.uri}');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
          print('✅ Token ajouté aux headers');
        } else {
          print('❌ Aucun token trouvé - authentification requise');
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        if (error.response?.statusCode == 401) {
          // Token expired or invalid
          await _storage.delete(key: AppConstants.tokenKey);
          await _storage.delete(key: AppConstants.userKey);
          // You might want to navigate to login screen here
        }
        handler.next(error);
      },
    ));
  }

  // Authentication methods
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _dio.post(
        AppConstants.authEndpoint + '/login',
        data: {
          'username': email, // <-- clé corrigée pour le backend
          'password': password,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> register(String nom, String email, String password) async {
    try {
      final response = await _dio.post(
        AppConstants.authEndpoint + '/register',
        data: {
          'nom': nom,
          'email': email,
          'password': password,
        },
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> logout() async {
    try {
      await _dio.post(AppConstants.authEndpoint + '/logout');
    } on DioException catch (e) {
      // Even if logout fails on server, we should clear local storage
      print('Logout error: ${e.message}');
    } finally {
      await _storage.delete(key: AppConstants.tokenKey);
      await _storage.delete(key: AppConstants.userKey);
      await _storage.delete(key: AppConstants.roleKey);
    }
  }

  // Points de collecte methods
  Future<List<PointCollecte>> getPointsCollecte() async {
    try {
      final response = await _dio.get(AppConstants.pointsCollecteEndpoint);
      return (response.data as List)
          .map((json) => PointCollecte.fromJson(json))
          .toList();
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<PointCollecte> getPointCollecteById(int id) async {
    try {
      final response = await _dio.get('${AppConstants.pointsCollecteEndpoint}/$id');
      return PointCollecte.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<PointCollecte> createPointCollecte(PointCollecte pointCollecte) async {
    try {
      final response = await _dio.post(
        AppConstants.pointsCollecteEndpoint,
        data: pointCollecte.toJson(),
      );
      return PointCollecte.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<PointCollecte> updatePointCollecte(int id, PointCollecte pointCollecte) async {
    try {
      final response = await _dio.put(
        '${AppConstants.pointsCollecteEndpoint}/$id',
        data: pointCollecte.toJson(),
      );
      return PointCollecte.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> deletePointCollecte(int id) async {
    try {
      await _dio.delete('${AppConstants.pointsCollecteEndpoint}/$id');
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Collectes methods
  Future<List<Collecte>> getCollectes() async {
    try {
      final response = await _dio.get(AppConstants.collectesEndpoint);
      return (response.data as List)
          .map((json) => Collecte.fromJson(json))
          .toList();
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Collecte> getCollecteById(int id) async {
    try {
      final response = await _dio.get('${AppConstants.collectesEndpoint}/$id');
      return Collecte.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Collecte> createCollecte(Collecte collecte) async {
    try {
      final response = await _dio.post(
        AppConstants.collectesEndpoint,
        data: collecte.toJson(),
      );
      return Collecte.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Collecte> updateCollecte(int id, Collecte collecte) async {
    try {
      final response = await _dio.put(
        '${AppConstants.collectesEndpoint}/$id',
        data: collecte.toJson(),
      );
      return Collecte.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> deleteCollecte(int id) async {
    try {
      await _dio.delete('${AppConstants.collectesEndpoint}/$id');
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Agent specific methods
  Future<List<Collecte>> getCollectesByAgent(int agentId) async {
    try {
      final response = await _dio.get('${AppConstants.collectesEndpoint}/agent/$agentId');
      return (response.data as List)
          .map((json) => Collecte.fromJson(json))
          .toList();
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Collecte> startCollecte(int id) async {
    try {
      final response = await _dio.post('${AppConstants.collectesEndpoint}/$id/start');
      return Collecte.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Collecte> completeCollecte(int id, double quantite, String observations) async {
    try {
      final response = await _dio.post(
        '${AppConstants.collectesEndpoint}/$id/complete',
        data: {
          'quantiteCollectee': quantite,
          'observations': observations,
        },
      );
      return Collecte.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Collecte> cancelCollecte(int id, String raison) async {
    try {
      final response = await _dio.post(
        '${AppConstants.collectesEndpoint}/$id/cancel',
        data: {
          'raison': raison,
        },
      );
      return Collecte.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Statistics methods
  Future<Map<String, dynamic>> getCollectesStatistics() async {
    try {
      final response = await _dio.get('${AppConstants.collectesEndpoint}/statistiques');
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> getCollectesStatisticsClient(int clientId) async {
    try {
      final response = await _dio.get('${AppConstants.collectesEndpoint}/statistiques/client/$clientId');
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> getPointsCollecteStatistics() async {
    try {
      final response = await _dio.get('${AppConstants.pointsCollecteEndpoint}/statistiques');
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Notifications
  Future<List<Map<String, dynamic>>> getNotificationsByUser(int userId) async {
    try {
      final response = await _dio.get(AppConstants.notificationsEndpoint + '/utilisateur/$userId');
      return (response.data as List).map((json) => Map<String, dynamic>.from(json)).toList();
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // --- AJOUTS MANQUANTS POUR LES FONCTIONNALITÉS ---

  // CLIENT : collectes par client
  Future<List<Collecte>> getCollectesByClient(int clientId) async {
    try {
      final response = await _dio.get('${AppConstants.collectesEndpoint}/client/$clientId');
      return (response.data as List)
          .map((json) => Collecte.fromJson(json))
          .toList();
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // SIGNALEMENTS : liste par client
  Future<List<Map<String, dynamic>>> getSignalementsByClient(int clientId) async {
    try {
      final response = await _dio.get('${AppConstants.signalementsEndpoint}/utilisateur/$clientId');
      return (response.data as List).map((json) => Map<String, dynamic>.from(json)).toList();
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // SIGNALEMENTS : ajout
  Future<void> ajouterSignalement(Map<String, dynamic> data) async {
    try {
      // Debug: Vérifier le token
      final token = await _storage.read(key: AppConstants.tokenKey);
      print('Token pour signalement: $token');
      print('Data envoyée: $data');
      
      await _dio.post(AppConstants.signalementsEndpoint, data: data);
    } on DioException catch (e) {
      print('Erreur lors de l\'ajout de signalement: ${e.response?.statusCode} - ${e.response?.data}');
      throw _handleDioError(e);
    }
  }

  // TOURNÉES : liste par agent
  Future<List<Map<String, dynamic>>> getTourneesByAgent(int agentId) async {
    try {
      final response = await _dio.get('${AppConstants.tourneesEndpoint}/agent/$agentId');
      return (response.data as List).map((json) => Map<String, dynamic>.from(json)).toList();
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // COLLECTES : validation collecte par agent
  Future<void> validateCollecte(Map<String, dynamic> data) async {
    try {
      await _dio.post('${AppConstants.collectesEndpoint}/valider', data: data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // NOTIFICATIONS : marquer comme lue
  Future<void> markNotificationAsRead(int notificationId) async {
    try {
      await _dio.put('${AppConstants.notificationsEndpoint}/$notificationId/lue');
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // NOTIFICATIONS : suppression
  Future<void> deleteNotification(int notificationId) async {
    try {
      await _dio.delete('${AppConstants.notificationsEndpoint}/$notificationId');
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // PROFIL : mise à jour
  Future<void> updateProfile(Map<String, dynamic> data) async {
    try {
      await _dio.put('${AppConstants.utilisateursEndpoint}/${data['id']}', data: data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // PROFIL : changement de mot de passe
  Future<void> changePassword(Map<String, dynamic> data) async {
    try {
      await _dio.post('${AppConstants.utilisateursEndpoint}/changer-mot-de-passe', data: data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // File upload methods
  Future<Map<String, dynamic>> uploadCollecteImage(File imageFile) async {
    try {
      String fileName = imageFile.path.split('/').last;
      FormData formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          imageFile.path,
          filename: fileName,
        ),
      });

      final response = await _dio.post(
        '/files/upload/collecte',
        data: formData,
        options: Options(
          headers: {
            'Content-Type': 'multipart/form-data',
          },
        ),
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> uploadProfileImage(File imageFile) async {
    try {
      String fileName = imageFile.path.split('/').last;
      FormData formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          imageFile.path,
          filename: fileName,
        ),
      });

      final response = await _dio.post(
        '/files/upload/profile',
        data: formData,
        options: Options(
          headers: {
            'Content-Type': 'multipart/form-data',
          },
        ),
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> getUploadConfig() async {
    try {
      final response = await _dio.get('/files/config');
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Error handling
  String _handleDioError(DioException error) {
    print('DioError: ${error.type} - ${error.message}');
    print('Error response: ${error.response?.data}');
    
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Délai de connexion dépassé. Vérifiez votre connexion réseau.';
      case DioExceptionType.connectionError:
        return 'Impossible de se connecter au serveur. Vérifiez que le serveur est démarré.';
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        if (statusCode == 401) {
          return 'Email ou mot de passe incorrect';
        } else if (statusCode == 403) {
          return 'Accès refusé';
        } else if (statusCode == 404) {
          return 'Service non trouvé';
        } else if (statusCode == 500) {
          return 'Erreur du serveur. Veuillez réessayer plus tard.';
        } else {
          final data = error.response?.data;
          String message = AppConstants.unknownError;
          if (data != null) {
            try {
              if (data is Map && data.containsKey('message')) {
                message = data['message'].toString();
              } else if (data is String) {
                message = data;
              } else {
                message = data.toString();
              }
            } catch (_) {
              message = AppConstants.unknownError;
            }
          }
          return message;
        }
      case DioExceptionType.cancel:
        return 'Requête annulée';
      default:
        return 'Erreur de connexion: ${error.message}';
    }
  }
} 