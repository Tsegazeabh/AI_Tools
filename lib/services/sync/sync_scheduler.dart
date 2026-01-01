import 'package:workmanager/workmanager.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'sync_service.dart';

class SyncScheduler {
  static const String syncTaskName = 'syncAITools';
  static const String notificationChannelId = 'sync_notifications';
  static const String notificationChannelName = 'Sync Notifications';

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    // Initialize notifications
    await _initializeNotifications();

    // Initialize workmanager
    await Workmanager().initialize(
      callbackDispatcher,
      isInDebugMode: false,
    );
  }

  Future<void> _initializeNotifications() async {
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(initSettings);

    // Create notification channel for Android
    const androidChannel = AndroidNotificationChannel(
      notificationChannelId,
      notificationChannelName,
      description: 'Notifications for AI tools sync',
      importance: Importance.low,
    );

    await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(androidChannel);
  }

  Future<void> schedulePeriodicSync({
    required String frequency,
  }) async {
    // Cancel existing tasks
    await Workmanager().cancelByUniqueName(syncTaskName);

    // Calculate minimum interval based on frequency
    // Workmanager requires minimum 15 minutes for periodic tasks
    Duration minimumInterval;
    switch (frequency) {
      case 'hourly':
        minimumInterval = const Duration(minutes: 15); // Minimum allowed
        break;
      case 'daily':
        minimumInterval = const Duration(hours: 24);
        break;
      case 'weekly':
        minimumInterval = const Duration(days: 7);
        break;
      default:
        return;
    }

    // Schedule periodic task
    // Note: Workmanager 0.9.0+ uses minimumInterval parameter name
    await Workmanager().registerPeriodicTask(
      syncTaskName,
      syncTaskName,
      frequency: minimumInterval,
      constraints: Constraints(
        networkType: NetworkType.connected,
        requiresBatteryNotLow: true,
        requiresCharging: false,
        requiresDeviceIdle: false,
        requiresStorageNotLow: false,
      ),
      initialDelay: const Duration(minutes: 15),
    );
  }

  Future<void> cancelSync() async {
    await Workmanager().cancelByUniqueName(syncTaskName);
  }

  Future<void> triggerImmediateSync() async {
    await Workmanager().registerOneOffTask(
      '${syncTaskName}_immediate',
      syncTaskName,
      initialDelay: const Duration(seconds: 5),
      constraints: Constraints(
        networkType: NetworkType.connected,
      ),
    );
  }

  Future<void> showSyncNotification({
    required String title,
    required String body,
    bool success = true,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      notificationChannelId,
      notificationChannelName,
      channelDescription: 'Notifications for AI tools sync',
      importance: Importance.low,
      priority: Priority.low,
    );

    const iosDetails = DarwinNotificationDetails();

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch % 100000,
      title,
      body,
      notificationDetails,
    );
  }
}

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      final syncService = SyncService();

      // Default sources for automatic sync
      final sources = [
        SyncSource.aitoolsApi,
        SyncSource.github,
      ];

      await syncService.syncFromSources(sources);

      return Future.value(true);
    } catch (e) {
      return Future.value(false);
    }
  });
}
