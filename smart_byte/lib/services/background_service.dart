import 'package:workmanager/workmanager.dart';
import 'package:smart_byte/services/local_notification_service.dart';
import 'package:smart_byte/utils/expiring_food_notification_service.dart';
import 'package:firebase_core/firebase_core.dart';
// --- 1. The Background Dispatcher (The Queue Processor) ---
// This MUST be a top-level function, outside of any class.
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    print("⚙️ Background Queue starting task: $taskName");

    try {
      // Initialize tools needed for background work
      await LocalNotificationService().init();
      await Firebase.initializeApp();
      // Route the task name to the actual function logic
      switch (taskName) {
        case 'periodic_notification':
          await _handlePeriodicNotification(inputData);
          break;
        case 'sync_database':
          await _handleDatabaseSync(inputData);
          break;
        case 'one_off_reminder':
          await _handleOneOffReminder(inputData);
          break;
        case kExpiringFoodTaskName:

          print("⚠️--------------------------------------------------");
          await notifyExpiringFoods();

          print("⚠️--------------------------------------------------");
          break;
        default:
          print("⚠️ Unknown task added to queue: $taskName");
      }

      print("✅ Task $taskName completed successfully.");
      return Future.value(true); // Tells Android to remove it from the queue
    } catch (e) {
      print("❌ Task $taskName failed: $e");
      return Future.value(false); // Tells Android to try again later
    }
  });
}

// --- 2. Your Specific Task Functions ---

Future<void> _handlePeriodicNotification(Map<String, dynamic>? data) async {
  LocalNotificationService().showNotification(
    id: DateTime.now().millisecond,
    title: 'Time to Check Pantry!',
    body: data?['message'] ?? 'Open Smart Byte to see expiring items.',
    payload: 'periodic_sync',
  );
}

Future<void> _handleDatabaseSync(Map<String, dynamic>? data) async {
  // Put your SQLite or Firebase syncing logic here
  await Future.delayed(const Duration(seconds: 2));
  print("Database synced in background!");
}

Future<void> _handleOneOffReminder(Map<String, dynamic>? data) async {
  // Put custom reminder logic here
  print("Running one-off task: ${data?['custom_data']}");
}


// --- 3. The BackgroundService Class Wrapper ---
class BackgroundService {
  // Singleton pattern so you can call it from anywhere
  static final BackgroundService _instance = BackgroundService._internal();
  factory BackgroundService() => _instance;
  BackgroundService._internal();

  /// Initializes the Workmanager engine. Call this ONCE in _setupNotifications.
  Future<void> init() async {
    Workmanager().initialize(
      callbackDispatcher,
      isInDebugMode: true, // Set to false in production
    );
  }

  /// Adds a task to the Android/iOS Native Queue.
  /// [taskName] must match a case in the callbackDispatcher switch statement.
  void addTask({
    required String taskName, 
    Map<String, dynamic>? payload,
    bool isPeriodic = false,
  }) {
    if (isPeriodic) {
      // Adds a repeating task to the queue (Minimum 15 mins on Android)
      Workmanager().registerPeriodicTask(
        "periodic_$taskName", // Unique ID for the OS
        taskName,
        inputData: payload,
        frequency: const Duration(minutes: 1),
        constraints: Constraints(requiresBatteryNotLow: true),
      );
      print("📥 Added PERIODIC task to OS Queue: $taskName");
    } else {
      // Adds a single execution task to the queue
      Workmanager().registerOneOffTask(
        "oneoff_${DateTime.now().millisecondsSinceEpoch}", 
        taskName,
        inputData: payload,
        initialDelay: const Duration(seconds: 10), // Optional delay
      );
      print("📥 Added ONE-OFF task to OS Queue: $taskName");
    }
  }

  /// Optional: Clear all tasks if the user logs out
  void clearQueue() {
    Workmanager().cancelAll();
    print("🗑️ Background Queue cleared.");
  }

  /// Schedules a **daily** check that notifies the user about the 3
  /// soonest-to-expire food items in their pantry.
  ///
  /// The task is registered as a periodic Workmanager task with a 24-hour
  /// frequency. It is safe to call this multiple times – Workmanager will
  /// replace any existing registration with the same unique ID.
  void scheduleExpiringFoodDailyCheck() {
    Workmanager().registerPeriodicTask(
      'periodic_$kExpiringFoodTaskName', // Unique OS-level ID
      kExpiringFoodTaskName,             // Must match the switch case
      frequency: const Duration(minutes:15),
      constraints: Constraints(
        requiresBatteryNotLow: true,
        requiresStorageNotLow: false,
      ),
    );
    print('📥 Scheduled daily expiring-food check.');
  }

   void scheduleExpiringFoodInstantCheck() {
    Workmanager().registerOneOffTask(
      'instant_$kExpiringFoodTaskName', // Unique OS-level ID
      kExpiringFoodTaskName,             // Must match the switch case
      constraints: Constraints(
        requiresBatteryNotLow: true,
        requiresStorageNotLow: false,
      ),
    );
    print('📥 Scheduled daily expiring-food check.');
  }
}