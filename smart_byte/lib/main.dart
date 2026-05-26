import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'components/auth-page.dart';
import 'components/barCodeScanner.dart';
import 'firebase_options.dart';
import 'models/ingredient_type.dart';
import 'screens/calendar_screen.dart';
import 'screens/pantry_tab.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'services/ingredient_types_service.dart';
import 'services/user_custom_ingredient_types_service.dart';
import 'services/user_foods_service.dart';
import 'screens/recipe_suggestions_screen.dart';
import 'services/local_notification_service.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

import 'services/background_service.dart';

import 'utils/expiring_food_notification_service.dart';
import 'theme/app_theme.dart';

/// Global navigator key so that [LocalNotificationService] tap callbacks can
/// trigger navigation without needing a [BuildContext].
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();


Future<void> main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  print("-----------------------------------------------------------------------------");
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  } on FirebaseException catch (e) {
    if (e.code != 'duplicate-app') rethrow;
  }
  print("-----------------------------------------------------------------------------");
  
  await LocalNotificationService().init();
  print("-----------------------------------------------------------------------------");

  // ── Foreground / background-resumed tap handler ──────────────────────────
  // Called by onDidReceiveNotificationResponse when the app is already running.
  LocalNotificationService.onNotificationTap = (String payload) {
    _navigateForPayload(payload);
  };

  // ── Cold-start tap handler ────────────────────────────────────────────────
  // When the user taps a notification while the app is fully terminated,
  // flutter_local_notifications does NOT call onDidReceiveNotificationResponse.
  // Instead we must check getNotificationAppLaunchDetails() here, before runApp.
  final launchDetails = await LocalNotificationService()
      .getNotificationLaunchDetails();
  final launchPayload = launchDetails?.notificationResponse?.payload;

  runApp(MyApp(
    // Pass a pending payload to MyApp so it can navigate after the first frame.
    pendingPayload: launchPayload,
  ));
  FlutterNativeSplash.remove();
}

/// Central navigation handler – safe to call from any context.
/// Uses [navigatorKey] to push/replace the route without a BuildContext.
void _navigateForPayload(String payload) {
  if (payload == kExpiringFood72hPayload) {
    if (FirebaseAuth.instance.currentUser == null) return;
    final state = navigatorKey.currentState;
    if (state == null) {
      // Navigator not mounted yet; defer until after the first frame.
      WidgetsBinding.instance.addPostFrameCallback((_) => _navigateForPayload(payload));
      return;
    }
    state.pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const HomeScreen(initialPantryFilter: PantryExpiryFilter.within72h),
      ),
      (route) => false,
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.pendingPayload});

  /// Payload from a cold-start notification tap. When non-null, the app will
  /// navigate to the appropriate screen after the navigator is ready.
  final String? pendingPayload;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Byte',
      navigatorKey: navigatorKey,
      theme: buildLightTheme(),
      home: _AppRoot(pendingPayload: pendingPayload),
    );
  }
}

/// Root widget that handles the auth gate and cold-start notification redirect.
class _AppRoot extends StatefulWidget {
  const _AppRoot({this.pendingPayload});
  final String? pendingPayload;

  @override
  State<_AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<_AppRoot> {
  @override
  void initState() {
    super.initState();
    // If the app was launched by tapping a notification, navigate once the
    // navigator is ready (i.e., after the first frame).
    if (widget.pendingPayload != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _navigateForPayload(widget.pendingPayload!);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.userChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasData) {
          if (!snapshot.data!.emailVerified) {
            return const AuthScreen();
          }
          return const HomeScreen();
        }
        return const AuthScreen();
      },
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.initialPantryFilter = PantryExpiryFilter.all,
  });

  /// When set, the Pantry tab will open with this filter pre-activated.
  /// Used when navigating from a notification tap.
  final PantryExpiryFilter initialPantryFilter;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  final UserFoodsService _userFoodsService = UserFoodsService();
  final IngredientTypesService _ingredientTypesService = IngredientTypesService();
  final UserCustomIngredientTypesService _userCustomIngredientTypesService =
      UserCustomIngredientTypesService();
  late TabController _tabController;

  // Index of the Pantry tab inside the TabBar.
  static const int _pantryTabIndex = 3;

  @override
  void initState() {
    super.initState();
    // Jump straight to the Pantry tab when opened from a notification tap.
    final startIndex = widget.initialPantryFilter != PantryExpiryFilter.all
        ? _pantryTabIndex
        : 0;
    _tabController = TabController(length: 4, vsync: this, initialIndex: startIndex);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _setupNotifications();
    });
  }

  Future<void> _setupNotifications() async {
    // 1. Ask for permission — guard against concurrent requests (can happen when
    //    pushAndRemoveUntil creates a second HomeScreen during integration tests).
    bool hasPermission = false;
    try {
      hasPermission = await LocalNotificationService().askForPermissionAndShow() ?? false;
    } on PlatformException catch (e) {
      if (e.code == 'permissionRequestInProgress') {
        // Another HomeScreen already has a request in flight; treat as no-op.
        hasPermission = false;
      } else {
        rethrow;
      }
    }
    
    // 2. Initialize our Service Wrapper
    await BackgroundService().init();

    //await notifyExpiringFoods();

    if (hasPermission) {
      // 3. Add a periodic task to the queue!

      print("-----------------------------------------------------------------------------");
      print("permission");
      print("-----------------------------------------------------------------------------");
      BackgroundService().scheduleExpiringFoodInstantCheck();
      
      BackgroundService().scheduleExpiringFoodDailyCheck();

      // Example: You can also add a one-off task anywhere in your app:
      // BackgroundService().addTask(
      //   taskName: 'sync_database',
      //   payload: {'userId': '12345'},
      // );
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }


  Future<void> _addFoodFromScan(
    IngredientType ingredientType,
    String? brand,
    String expiryDate,
    int quantity,
    double? amount,
    String? barcode,
    Map<String, dynamic>? sourceProductData,
  ) async {
    try {
      await _userFoodsService.addIngredientTypeFood(
        type: ingredientType,
        brand: brand,
        expiryDate: expiryDate,
        quantity: quantity,
        amount: amount,
        barcode: barcode,
        sourceProductData: sourceProductData,
        source: 'scan',
      );
      if (mounted) {
        final s = AppSemantics.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Alimento adicionado com sucesso!',
              style: TextStyle(color: s.onSuccess),
            ),
            backgroundColor: s.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        final cs = Theme.of(context).colorScheme;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Erro ao adicionar: $e',
              style: TextStyle(color: cs.onError),
            ),
            backgroundColor: cs.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Byte'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: TabBarView(
          controller: _tabController,
          children: [
            KeyedSubtree(
              key: const PageStorageKey<String>('home_tab_scanner'),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 10, 18, 8),
                  child: BarCode(
                    ingredientTypesService: _ingredientTypesService,
                    customIngredientTypesService: _userCustomIngredientTypesService,
                    onAddToMyFoods: _addFoodFromScan,
                    onOpenCalendarTab: () {
                      if (_tabController.index != 1) {
                        _tabController.animateTo(1);
                      }
                    },
                    onOpenPantryTab: () {
                      if (_tabController.index != 3) {
                        _tabController.animateTo(3);
                      }
                    },
                    userFoodsService: _userFoodsService,
                  ),
                ),
              ),
            ),
            const KeyedSubtree(
              key: PageStorageKey<String>('home_tab_calendar'),
              child: CalendarBody(),
            ),
            const KeyedSubtree(
              key: PageStorageKey<String>('home_tab_recipes'),
              child: RecipeSuggestionsScreen(),
            ),
            KeyedSubtree(
              key: const PageStorageKey<String>('home_tab_pantry'),
              child: PantryTab(
                userFoodsService: _userFoodsService,
                initialExpiryFilter: widget.initialPantryFilter,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Material(
            elevation: 6,
            shadowColor: Theme.of(context).colorScheme.shadow.withValues(alpha: 0.22),
            surfaceTintColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.06),
            color: Theme.of(context).colorScheme.surfaceContainerHigh,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.navPill),
            ),
            clipBehavior: Clip.antiAlias,
            child: TabBar(
              controller: _tabController,
              tabs: const [
                Tab(icon: Icon(Icons.qr_code_scanner), text: 'Scanner'),
                Tab(icon: Icon(Icons.calendar_month), text: 'Calendário'),
                Tab(icon: Icon(Icons.restaurant_menu), text: 'Receitas'),
                Tab(icon: Icon(Icons.kitchen), text: 'Despensa'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}