import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import '../constants/app_constants.dart';
import '../models/user.dart';
import 'api_service.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final ApiService _apiService = ApiService();

  User? _currentUser;
  String? _currentToken;

  User? get currentUser => _currentUser;
  String? get currentToken => _currentToken;
  bool get isAuthenticated => _currentToken != null && _currentUser != null;

  // Initialize auth service and check for existing session
  Future<bool> initialize() async {
    try {
      final token = await _storage.read(key: AppConstants.tokenKey);
      final userData = await _storage.read(key: AppConstants.userKey);

      if (token != null && userData != null) {
        // Check if token is still valid
        if (!JwtDecoder.isExpired(token)) {
          _currentToken = token;
          _currentUser = User.fromJson(jsonDecode(userData));
          return true;
        } else {
          // Token expired, clear storage
          await _clearStorage();
        }
      }
      return false;
    } catch (e) {
      print('Error initializing auth service: $e');
      await _clearStorage();
      return false;
    }
  }

  // Login with username and password
  Future<bool> login(String username, String password) async {
    try {
      print('🔐 Attempting login for username: $username');
      final response = await _apiService.login(username, password);
      
      print('🔐 Login response received: ${response.keys}');
      
      if (response['token'] != null && response['utilisateur'] != null) {
        final token = response['token'];
        final user = User.fromJson(response['utilisateur']);

        print('🔐 User parsed successfully: ID=${user.id}, Role=${user.role}');

        // Store token and user data
        await _storage.write(key: AppConstants.tokenKey, value: token);
        await _storage.write(key: AppConstants.userKey, value: jsonEncode(user.toJson()));
        await _storage.write(key: AppConstants.roleKey, value: user.role);

        _currentToken = token;
        _currentUser = user;

        print('🔐 Login successful - Token and user stored');
        return true;
      } else {
        print('❌ Login failed - Missing token or user data');
        return false;
      }
    } catch (e) {
      print('❌ Login error: $e');
      return false;
    }
  }

  // Register new user
  Future<bool> register(String nom, String email, String password) async {
    try {
      final response = await _apiService.register(nom, email, password);
      
      if (response['token'] != null && response['utilisateur'] != null) {
        final token = response['token'];
        final user = User.fromJson(response['utilisateur']);

        // Store token and user data
        await _storage.write(key: AppConstants.tokenKey, value: token);
        await _storage.write(key: AppConstants.userKey, value: jsonEncode(user.toJson()));
        await _storage.write(key: AppConstants.roleKey, value: user.role);

        _currentToken = token;
        _currentUser = user;

        return true;
      }
      return false;
    } catch (e) {
      print('Register error: $e');
      return false;
    }
  }

  // Logout user
  Future<void> logout() async {
    try {
      await _apiService.logout();
    } catch (e) {
      print('Logout API error: $e');
    } finally {
      await _clearStorage();
      _currentUser = null;
      _currentToken = null;
    }
  }

  // Check if user has specific role
  bool hasRole(String role) {
    return _currentUser?.role == role;
  }

  bool get isAdmin => hasRole(AppConstants.roleAdmin);
  bool get isAgent => hasRole(AppConstants.roleAgent);
  bool get isClient => hasRole(AppConstants.roleClient);

  // Get user role
  String? get userRole => _currentUser?.role;

  // Update current user data
  Future<void> updateUserData(User user) async {
    _currentUser = user;
    await _storage.write(key: AppConstants.userKey, value: jsonEncode(user.toJson()));
  }

  // Refresh token (if needed)
  Future<bool> refreshToken() async {
    try {
      // This would typically call a refresh endpoint
      // For now, we'll just check if current token is valid
      if (_currentToken != null && !JwtDecoder.isExpired(_currentToken!)) {
        return true;
      }
      return false;
    } catch (e) {
      print('Token refresh error: $e');
      return false;
    }
  }

  // Get token expiration date
  DateTime? getTokenExpiration() {
    if (_currentToken != null) {
      try {
        final decodedToken = JwtDecoder.decode(_currentToken!);
        final exp = decodedToken['exp'];
        if (exp != null) {
          return DateTime.fromMillisecondsSinceEpoch(exp * 1000);
        }
      } catch (e) {
        print('Error decoding token: $e');
      }
    }
    return null;
  }

  // Check if token will expire soon (within 5 minutes)
  bool isTokenExpiringSoon() {
    final expiration = getTokenExpiration();
    if (expiration != null) {
      final now = DateTime.now();
      final difference = expiration.difference(now);
      return difference.inMinutes <= 5;
    }
    return false;
  }

  // Clear all stored data
  Future<void> _clearStorage() async {
    await _storage.delete(key: AppConstants.tokenKey);
    await _storage.delete(key: AppConstants.userKey);
    await _storage.delete(key: AppConstants.roleKey);
    await _storage.delete(key: AppConstants.fcmTokenKey);
  }

  // Get stored FCM token
  Future<String?> getFcmToken() async {
    return await _storage.read(key: AppConstants.fcmTokenKey);
  }

  // Store FCM token
  Future<void> setFcmToken(String token) async {
    await _storage.write(key: AppConstants.fcmTokenKey, value: token);
  }
} 