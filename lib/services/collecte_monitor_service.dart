import 'dart:async';
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/app_constants.dart';
import '../models/collecte.dart';
import '../models/user.dart';
import 'api_service.dart';
import 'notification_service.dart';

class CollecteMonitorService {
  static final CollecteMonitorService _instance = CollecteMonitorService._internal();
  factory CollecteMonitorService() => _instance;
  CollecteMonitorService._internal();

  Timer? _monitorTimer;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final ApiService _apiService = ApiService();
  final NotificationService _notificationService = NotificationService();
  
  List<Collecte> _lastKnownCollectes = [];
  User? _currentUser;

  // Démarrer la surveillance
  Future<void> startMonitoring() async {
    await _loadUser();
    if (_currentUser == null) return;

    // Vérifier toutes les 5 minutes
    _monitorTimer = Timer.periodic(const Duration(minutes: 5), (timer) {
      _checkCollectes();
    });

    // Vérification immédiate
    await _checkCollectes();
  }

  // Arrêter la surveillance
  void stopMonitoring() {
    _monitorTimer?.cancel();
    _monitorTimer = null;
  }

  // Charger l'utilisateur
  Future<void> _loadUser() async {
    try {
      final userJson = await _storage.read(key: AppConstants.userKey);
      if (userJson != null) {
        _currentUser = User.fromJson(Map<String, dynamic>.from(jsonDecode(userJson)));
      }
    } catch (e) {
      print('Erreur lors du chargement de l\'utilisateur: $e');
    }
  }

  // Vérifier les collectes
  Future<void> _checkCollectes() async {
    if (_currentUser == null) return;

    try {
      final collectes = await _apiService.getCollectesByClient(_currentUser!.id!);
      await _analyzeCollectes(collectes);
      _lastKnownCollectes = collectes;
    } catch (e) {
      print('Erreur lors de la vérification des collectes: $e');
    }
  }

  // Analyser les collectes pour détecter les changements
  Future<void> _analyzeCollectes(List<Collecte> currentCollectes) async {
    if (_lastKnownCollectes.isEmpty) {
      // Première vérification, pas de comparaison
      return;
    }

    // Créer des maps pour faciliter la comparaison
    final Map<int, Collecte> lastCollectesMap = {
      for (var c in _lastKnownCollectes) c.id!: c
    };
    final Map<int, Collecte> currentCollectesMap = {
      for (var c in currentCollectes) c.id!: c
    };

    // Vérifier les changements de statut
    for (final collecte in currentCollectes) {
      final lastCollecte = lastCollectesMap[collecte.id];
      if (lastCollecte != null && lastCollecte.statut != collecte.statut) {
        await _handleStatusChange(lastCollecte, collecte);
      }
    }

    // Vérifier les retards
    await _checkDelays(currentCollectes);
  }

  // Gérer les changements de statut
  Future<void> _handleStatusChange(Collecte oldCollecte, Collecte newCollecte) async {
    switch (newCollecte.statut) {
      case StatutCollecte.annulee:
        await _notificationService.showCollecteAnnulationNotification(
          pointCollecte: newCollecte.pointCollecte?.nom ?? 'Point inconnu',
          raison: 'Collecte annulée par l\'administration',
          datePrevue: newCollecte.dateCollecte ?? DateTime.now(),
        );
        break;
      
      case StatutCollecte.enCours:
        await _notificationService.showCollectePlanifieeNotification(
          pointCollecte: newCollecte.pointCollecte?.nom ?? 'Point inconnu',
          datePrevue: newCollecte.dateCollecte ?? DateTime.now(),
          agent: newCollecte.agent?.nom ?? 'Agent non assigné',
        );
        break;
      
      case StatutCollecte.terminee:
        // Notification de collecte terminée
        await _notificationService.showSensibilisationNotification(
          titre: 'Collecte terminée',
          message: 'La collecte au point "${newCollecte.pointCollecte?.nom}" a été terminée avec succès.',
        );
        break;
      
      default:
        break;
    }
  }

  // Vérifier les retards
  Future<void> _checkDelays(List<Collecte> collectes) async {
    final now = DateTime.now();
    
    for (final collecte in collectes) {
      if (collecte.statut == StatutCollecte.planifiee && 
          collecte.dateCollecte != null) {
        
        final delay = now.difference(collecte.dateCollecte!);
        
        // Si la collecte est en retard de plus de 30 minutes
        if (delay.inMinutes > 30) {
          await _notificationService.showCollecteRetardNotification(
            pointCollecte: collecte.pointCollecte?.nom ?? 'Point inconnu',
            raison: 'Retard de ${delay.inMinutes} minutes',
            datePrevue: collecte.dateCollecte!,
          );
        }
      }
    }
  }

  // Vérifier les collectes planifiées pour aujourd'hui
  Future<void> checkTodayCollectes() async {
    if (_currentUser == null) return;

    try {
      final collectes = await _apiService.getCollectesByClient(_currentUser!.id!);
      final today = DateTime.now();
      final todayCollectes = collectes.where((c) {
        if (c.dateCollecte == null) return false;
        return c.dateCollecte!.year == today.year &&
               c.dateCollecte!.month == today.month &&
               c.dateCollecte!.day == today.day &&
               c.statut == StatutCollecte.planifiee;
      }).toList();

      if (todayCollectes.isNotEmpty) {
        await _notificationService.showSensibilisationNotification(
          titre: 'Collectes du jour',
          message: 'Vous avez ${todayCollectes.length} collecte(s) planifiée(s) aujourd\'hui.',
        );
      }
    } catch (e) {
      print('Erreur lors de la vérification des collectes du jour: $e');
    }
  }

  // Programmer une notification de rappel
  Future<void> scheduleReminder(Collecte collecte) async {
    if (collecte.dateCollecte == null) return;

    // Rappel 1 heure avant
    final reminderTime = collecte.dateCollecte!.subtract(const Duration(hours: 1));
    final now = DateTime.now();

    if (reminderTime.isAfter(now)) {
      await _notificationService.scheduleNotification(
        id: collecte.id! + 1000, // ID unique pour éviter les conflits
        titre: 'Rappel de collecte',
        message: 'Une collecte est prévue dans 1 heure au point "${collecte.pointCollecte?.nom}"',
        scheduledDate: reminderTime,
        payload: 'collecte_reminder_${collecte.id}',
      );
    }
  }

  // Annuler les rappels pour une collecte
  Future<void> cancelReminders(int collecteId) async {
    await _notificationService.cancelNotification(collecteId + 1000);
  }

  // Vérifier les collectes en retard (pour les tests)
  Future<void> checkDelayedCollectes() async {
    if (_currentUser == null) return;

    try {
      final collectes = await _apiService.getCollectesByClient(_currentUser!.id!);
      final now = DateTime.now();
      
      for (final collecte in collectes) {
        if (collecte.statut == StatutCollecte.planifiee && 
            collecte.dateCollecte != null &&
            collecte.dateCollecte!.isBefore(now)) {
          
          final delay = now.difference(collecte.dateCollecte!);
          await _notificationService.showCollecteRetardNotification(
            pointCollecte: collecte.pointCollecte?.nom ?? 'Point inconnu',
            raison: 'Retard de ${delay.inMinutes} minutes',
            datePrevue: collecte.dateCollecte!,
          );
        }
      }
    } catch (e) {
      print('Erreur lors de la vérification des collectes en retard: $e');
    }
  }
} 