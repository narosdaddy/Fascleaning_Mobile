import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();

  User? _user;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _authService.isAuthenticated;
  bool get isAdmin => _authService.isAdmin;
  bool get isAgent => _authService.isAgent;
  bool get isClient => _authService.isClient;

  // Initialize auth provider
  Future<bool> initialize() async {
    _setLoading(true);
    try {
      final isLoggedIn = await _authService.initialize();
      if (isLoggedIn) {
        _user = _authService.currentUser;
      }
      _setLoading(false);
      return isLoggedIn;
    } catch (e) {
      _setError('Erreur lors de l\'initialisation: $e');
      _setLoading(false);
      return false;
    }
  }

  // Login
  Future<bool> login(String username, String password) async {
    _setLoading(true);
    _clearError();

    try {
      final success = await _authService.login(username, password);
      if (success) {
        _user = _authService.currentUser;
        notifyListeners();
      } else {
        _setError('Nom d\'utilisateur ou mot de passe incorrect');
      }
      _setLoading(false);
      return success;
    } catch (e) {
      _setError('Erreur de connexion: $e');
      _setLoading(false);
      return false;
    }
  }

  // Register
  Future<bool> register(String nom, String email, String password) async {
    _setLoading(true);
    _clearError();

    try {
      final success = await _authService.register(nom, email, password);
      if (success) {
        _user = _authService.currentUser;
        notifyListeners();
      } else {
        _setError('Erreur lors de l\'inscription');
      }
      _setLoading(false);
      return success;
    } catch (e) {
      _setError('Erreur d\'inscription: $e');
      _setLoading(false);
      return false;
    }
  }

  // Logout
  Future<void> logout() async {
    _setLoading(true);
    try {
      await _authService.logout();
      _user = null;
      notifyListeners();
    } catch (e) {
      _setError('Erreur lors de la déconnexion: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Update user data
  Future<void> updateUser(User user) async {
    try {
      await _authService.updateUserData(user);
      _user = user;
      notifyListeners();
    } catch (e) {
      _setError('Erreur lors de la mise à jour: $e');
    }
  }

  // Clear error
  void clearError() {
    _clearError();
  }

  // Private methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }
} 