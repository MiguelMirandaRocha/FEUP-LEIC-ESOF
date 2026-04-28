import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class LocalNotificationService {
  // Singleton pattern (Optional but recommended for services)
  static final LocalNotificationService _instance = LocalNotificationService._internal();
  factory LocalNotificationService() => _instance;
  LocalNotificationService._internal();

  /// Constructor that injects a custom plugin instance – for testing only.
  factory LocalNotificationService.withPlugin(FlutterLocalNotificationsPlugin plugin) {
    final svc = LocalNotificationService._internal();
    svc._flutterLocalNotificationsPlugin = plugin;
    return svc;
  }

  FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    // 1. Define the Android icon (Ensure this icon exists in android/app/src/main/res/drawable)
    // '@mipmap/ic_launcher' uses your app's default launcher icon.
    const AndroidInitializationSettings initializationSettingsAndroid = 
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // 2. Define iOS initialization settings
    const DarwinInitializationSettings initializationSettingsDarwin = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    // 3. Combine platform settings
    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
    );

    // 4. Initialize the plugin
    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Handle what happens when the user taps the notification
        if (response.payload != null) {
          print('Notification payload: ${response.payload}');
          // Example: Navigate to a specific screen based on the payload
        }
      },
    );
  }

  // Method to trigger a simple notification
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    // Android specific details
    const AndroidNotificationDetails androidNotificationDetails = AndroidNotificationDetails(
      'main_channel_id', // Channel ID
      'Main Channel',    // Channel Name
      channelDescription: 'This channel is used for basic notifications.',
      importance: Importance.max,
      priority: Priority.high,
    );

    // iOS specific details
    const DarwinNotificationDetails darwinNotificationDetails = DarwinNotificationDetails();

    // Combine platform specific details
    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidNotificationDetails,
      iOS: darwinNotificationDetails,
    );

    // Show the notification
    await _flutterLocalNotificationsPlugin.show(
      id,
      title,
      body,
      notificationDetails,
      payload: payload,
    );
  }

  Future<void> showExpandedNotification({
    required int id,
    required String title,
    required String shortBody,   // The text shown when the notification is collapsed
    required String expandedBody, // The text shown when the user drags it down to expand
    String? summaryText,          // Small subtitle text at the bottom of the expanded view
    String? payload,
  }) async {
    
    // 1. Define the expandable text style
    final BigTextStyleInformation bigTextStyleInfo = BigTextStyleInformation(
      expandedBody,
      htmlFormatBigText: false, // Set to true if you want to use HTML tags like <b>bold</b>
      contentTitle: title, // Keeps the title the same when expanded
      summaryText: summaryText, 
    );

    // 2. Android specific details (Now including the styleInformation)
    final AndroidNotificationDetails androidNotificationDetails = AndroidNotificationDetails(
      'main_channel_id', 
      'Main Channel',    
      channelDescription: 'This channel is used for basic notifications.',
      importance: Importance.max,
      priority: Priority.high,
      styleInformation: bigTextStyleInfo, // <-- This is the magic line that makes it expandable
    );

    // 3. iOS specific details
    const DarwinNotificationDetails darwinNotificationDetails = DarwinNotificationDetails();

    // 4. Combine platform specific details
    final NotificationDetails notificationDetails = NotificationDetails(
      android: androidNotificationDetails,
      iOS: darwinNotificationDetails,
    );

    // 5. Show the notification
    await _flutterLocalNotificationsPlugin.show(
      id,
      title,
      shortBody,
      notificationDetails,
      payload: payload,
    );
  }
  
  Future<bool> askForPermissionAndShow() async {

  // 1. Request permission specifically for Android 13+
  final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
      _flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  // This will trigger the native Android pop-up asking the user to "Allow"
  final bool? granted = await androidImplementation?.requestNotificationsPermission();
  return granted??false;

}
}