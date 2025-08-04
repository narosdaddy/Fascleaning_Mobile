import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import '../constants/app_constants.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings();
    
    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Configuration des canaux Android
    await _createNotificationChannels();
  }

  Future<void> _createNotificationChannels() async {
    const AndroidNotificationChannel collecteChannel = AndroidNotificationChannel(
      'collectes',
      'Collectes',
      description: 'Notifications liées aux collectes',
      importance: Importance.high,
    );

    const AndroidNotificationChannel reclamationChannel = AndroidNotificationChannel(
      'reclamations',
      'Réclamations',
      description: 'Notifications liées aux réclamations',
      importance: Importance.defaultImportance,
    );

    const AndroidNotificationChannel sensibilisationChannel = AndroidNotificationChannel(
      'sensibilisation',
      'Sensibilisation',
      description: 'Messages d\'éducation et de sensibilisation',
      importance: Importance.low,
    );

    await _notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(collecteChannel);

    await _notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(reclamationChannel);

    await _notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(sensibilisationChannel);
  }

  void _onNotificationTapped(NotificationResponse response) {
    // Gérer le tap sur la notification
    print('Notification tapped: ${response.payload}');
  }

  // Notification de retard de collecte
  Future<void> showCollecteRetardNotification({
    required String pointCollecte,
    required String raison,
    required DateTime datePrevue,
  }) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'collectes',
      'Collectes',
      channelDescription: 'Notifications liées aux collectes',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
    );

    const NotificationDetails details = NotificationDetails(android: androidDetails);

    await _notifications.show(
      1,
      'Retard de collecte',
      'La collecte prévue le ${_formatDate(datePrevue)} au point "$pointCollecte" est en retard. Raison: $raison',
      details,
      payload: 'collecte_retard',
    );
  }

  // Notification d'annulation de collecte
  Future<void> showCollecteAnnulationNotification({
    required String pointCollecte,
    required String raison,
    required DateTime datePrevue,
  }) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'collectes',
      'Collectes',
      channelDescription: 'Notifications liées aux collectes',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
    );

    const NotificationDetails details = NotificationDetails(android: androidDetails);

    await _notifications.show(
      2,
      'Collecte annulée',
      'La collecte prévue le ${_formatDate(datePrevue)} au point "$pointCollecte" a été annulée. Raison: $raison',
      details,
      payload: 'collecte_annulation',
    );
  }

  // Notification de mise à jour de réclamation
  Future<void> showReclamationUpdateNotification({
    required String titre,
    required String nouveauStatut,
    String? commentaire,
  }) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'reclamations',
      'Réclamations',
      channelDescription: 'Notifications liées aux réclamations',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      showWhen: true,
    );

    const NotificationDetails details = NotificationDetails(android: androidDetails);

    String message = 'Votre réclamation "$titre" est maintenant $nouveauStatut';
    if (commentaire != null) {
      message += '. Commentaire: $commentaire';
    }

    await _notifications.show(
      3,
      'Mise à jour de réclamation',
      message,
      details,
      payload: 'reclamation_update',
    );
  }

  // Notification de sensibilisation
  Future<void> showSensibilisationNotification({
    required String titre,
    required String message,
    String? actionText,
  }) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'sensibilisation',
      'Sensibilisation',
      channelDescription: 'Messages d\'éducation et de sensibilisation',
      importance: Importance.low,
      priority: Priority.low,
      showWhen: true,
    );

    const NotificationDetails details = NotificationDetails(android: androidDetails);

    await _notifications.show(
      4,
      titre,
      message,
      details,
      payload: 'sensibilisation',
    );
  }

  // Notification de collecte planifiée
  Future<void> showCollectePlanifieeNotification({
    required String pointCollecte,
    required DateTime datePrevue,
    required String agent,
  }) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'collectes',
      'Collectes',
      channelDescription: 'Notifications liées aux collectes',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      showWhen: true,
    );

    const NotificationDetails details = NotificationDetails(android: androidDetails);

    await _notifications.show(
      5,
      'Collecte planifiée',
      'Une collecte est planifiée le ${_formatDate(datePrevue)} au point "$pointCollecte" par l\'agent $agent',
      details,
      payload: 'collecte_planifiee',
    );
  }

  // Programmer une notification pour plus tard
  Future<void> scheduleNotification({
    required int id,
    required String titre,
    required String message,
    required DateTime scheduledDate,
    String? payload,
  }) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'collectes',
      'Collectes',
      channelDescription: 'Notifications liées aux collectes',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    );

    const NotificationDetails details = NotificationDetails(android: androidDetails);

    await _notifications.zonedSchedule(
      id,
      titre,
      message,
      tz.TZDateTime.from(scheduledDate, tz.local),
      details,
      androidAllowWhileIdle: true,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      payload: payload,
    );
  }

  // Annuler toutes les notifications
  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  // Annuler une notification spécifique
  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} à ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
} 