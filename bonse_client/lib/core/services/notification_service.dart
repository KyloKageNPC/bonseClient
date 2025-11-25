import 'package:flutter/foundation.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'storage_service.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  final StorageService _storageService = StorageService();

  bool _initialized = false;

  // Initialize notification service
  Future<void> initialize() async {
    if (_initialized) return;

    // Initialize local notifications
    await _initializeLocalNotifications();

    // Request FCM permissions
    await _requestPermissions();

    // Get and save FCM token
    await _getFCMToken();

    // Listen to token refresh
    _fcm.onTokenRefresh.listen(_onTokenRefresh);

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle background message taps
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);

    // Check for initial message (app opened from terminated state)
    final initialMessage = await _fcm.getInitialMessage();
    if (initialMessage != null) {
      _handleMessageOpenedApp(initialMessage);
    }

    _initialized = true;
  }

  Future<void> _initializeLocalNotifications() async {
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Create notification channel for Android
    const androidChannel = AndroidNotificationChannel(
      'appointment_reminders',
      'Appointment Reminders',
      description: 'Notifications for upcoming appointments',
      importance: Importance.high,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(androidChannel);
  }

  Future<void> _requestPermissions() async {
    final settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    debugPrint('FCM Permission status: ${settings.authorizationStatus}');
  }

  Future<String?> _getFCMToken() async {
    try {
      final token = await _fcm.getToken();
      if (token != null) {
        await _storageService.setNotificationToken(token);
        debugPrint('FCM Token: $token');
      }
      return token;
    } catch (e) {
      debugPrint('Failed to get FCM token: $e');
      return null;
    }
  }

  void _onTokenRefresh(String token) async {
    await _storageService.setNotificationToken(token);
    debugPrint('FCM Token refreshed: $token');
    // TODO: Send new token to backend
  }

  void _handleForegroundMessage(RemoteMessage message) {
    debugPrint('Foreground message received: ${message.messageId}');

    // Show local notification
    final notification = message.notification;
    if (notification != null) {
      showLocalNotification(
        title: notification.title ?? 'New Message',
        body: notification.body ?? '',
        payload: message.data.toString(),
      );
    }
  }

  void _handleMessageOpenedApp(RemoteMessage message) {
    debugPrint('Message opened app: ${message.messageId}');
    // TODO: Navigate based on message data
    _navigateFromNotification(message.data);
  }

  void _onNotificationTapped(NotificationResponse response) {
    debugPrint('Notification tapped: ${response.payload}');
    // TODO: Navigate based on payload
  }

  void _navigateFromNotification(Map<String, dynamic> data) {
    // Handle navigation based on notification data
    final type = data['type'];
    // ignore: unused_local_variable
    final id = data['id']; // Will be used when navigation is implemented

    switch (type) {
      case 'appointment_reminder':
        // TODO: Navigate to appointment or waiting room
        break;
      case 'session_started':
        // TODO: Navigate to waiting room
        break;
      case 'task_assigned':
        // TODO: Navigate to tasks
        break;
      case 'document_shared':
        // TODO: Navigate to documents
        break;
      default:
        // Navigate to home
        break;
    }
  }

  // Show local notification
  Future<void> showLocalNotification({
    required String title,
    required String body,
    String? payload,
    int id = 0,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'appointment_reminders',
      'Appointment Reminders',
      channelDescription: 'Notifications for upcoming appointments',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(id, title, body, details, payload: payload);
  }

  // Schedule appointment reminder
  Future<void> scheduleAppointmentReminder({
    required String appointmentId,
    required String title,
    required DateTime scheduledTime,
    required Duration reminderBefore,
  }) async {
    final reminderTime = scheduledTime.subtract(reminderBefore);

    // Don't schedule if reminder time is in the past
    if (reminderTime.isBefore(DateTime.now())) return;

    final notificationId = appointmentId.hashCode + reminderBefore.inMinutes;

    String body;
    if (reminderBefore.inHours >= 24) {
      body = 'Your appointment is tomorrow';
    } else if (reminderBefore.inHours >= 1) {
      body = 'Your appointment is in ${reminderBefore.inHours} hour(s)';
    } else {
      body = 'Your appointment is in ${reminderBefore.inMinutes} minutes';
    }

    // For now, show immediate notification as a placeholder
    // In production, use timezone package for proper scheduling
    await showLocalNotification(
      title: title,
      body: body,
      payload: 'appointment:$appointmentId',
      id: notificationId,
    );

    debugPrint('Scheduled reminder for $appointmentId at $reminderTime');
  }

  // Schedule all reminders for an appointment (24h, 1h, 15min)
  Future<void> scheduleAllAppointmentReminders({
    required String appointmentId,
    required String providerName,
    required DateTime scheduledTime,
  }) async {
    final title = 'Appointment with $providerName';

    // 24 hours before
    await scheduleAppointmentReminder(
      appointmentId: appointmentId,
      title: title,
      scheduledTime: scheduledTime,
      reminderBefore: const Duration(hours: 24),
    );

    // 1 hour before
    await scheduleAppointmentReminder(
      appointmentId: appointmentId,
      title: title,
      scheduledTime: scheduledTime,
      reminderBefore: const Duration(hours: 1),
    );

    // 15 minutes before
    await scheduleAppointmentReminder(
      appointmentId: appointmentId,
      title: title,
      scheduledTime: scheduledTime,
      reminderBefore: const Duration(minutes: 15),
    );
  }

  // Cancel appointment reminders
  Future<void> cancelAppointmentReminders(String appointmentId) async {
    // Cancel all three reminders
    await _localNotifications.cancel(appointmentId.hashCode + 1440); // 24h
    await _localNotifications.cancel(appointmentId.hashCode + 60); // 1h
    await _localNotifications.cancel(appointmentId.hashCode + 15); // 15min
  }

  // Cancel all notifications
  Future<void> cancelAllNotifications() async {
    await _localNotifications.cancelAll();
  }


  // Get current FCM token
  Future<String?> getToken() async {
    return await _fcm.getToken();
  }

  // Subscribe to topic
  Future<void> subscribeToTopic(String topic) async {
    await _fcm.subscribeToTopic(topic);
  }

  // Unsubscribe from topic
  Future<void> unsubscribeFromTopic(String topic) async {
    await _fcm.unsubscribeFromTopic(topic);
  }
}
