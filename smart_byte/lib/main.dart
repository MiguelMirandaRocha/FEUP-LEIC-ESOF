import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'components/add_product_by_search.dart';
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
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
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
  static const int _pantryTabIndex = 4;

  @override
  void initState() {
    super.initState();
    // Jump straight to the Pantry tab when opened from a notification tap.
    final startIndex = widget.initialPantryFilter != PantryExpiryFilter.all
        ? _pantryTabIndex
        : 0;
    _tabController = TabController(length: 5, vsync: this, initialIndex: startIndex);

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

  Future<void> _addIngredientTypeManual(
    IngredientType type,
    String? brand,
    String expiryDate,
    int quantity,
    double? amount,
  ) async {
    try {
      await _userFoodsService.addIngredientTypeFood(
        type: type,
        brand: brand,
        expiryDate: expiryDate,
        quantity: quantity,
        amount: amount,
        source: 'manual',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Alimento adicionado com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao adicionar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _addFoodFromScan(
    IngredientType ingredientType,
    String? brand,
    String expiryDate,
    int quantity,
    double? amount,
    String? barcode,
    String? imageUrl,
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
        imageFrontUrl: imageUrl,
        sourceProductData: sourceProductData,
        source: 'scan',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Alimento adicionado com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao adicionar: $e'),
            backgroundColor: Colors.red,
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
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.qr_code_scanner), text: 'Scanner'),
            Tab(icon: Icon(Icons.search), text: 'Pesquisar'),
            Tab(icon: Icon(Icons.calendar_month), text: 'Calendar'),
            Tab(icon: Icon(Icons.restaurant_menu), text: 'Receitas'),
            Tab(icon: Icon(Icons.kitchen), text: 'Pantry'),
          ],
        ),
      ),
      body: SafeArea(
        child: TabBarView(
          controller: _tabController,
          children: [
            SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: BarCode(
                  ingredientTypesService: _ingredientTypesService,
                  onAddToMyFoods: _addFoodFromScan,
                  onEnterManually: () {
                    _tabController.animateTo(1);
                  },
                ),
              ),
            ),
            SingleChildScrollView(
              child:             AddProductBySearch(
                ingredientTypesService: _ingredientTypesService,
                customIngredientTypesService: _userCustomIngredientTypesService,
                onAddIngredientType: _addIngredientTypeManual,
              ),
            ),
            const CalendarBody(),
            const RecipeSuggestionsScreen(),
            PantryTab(userFoodsService: _userFoodsService, initialExpiryFilter: widget.initialPantryFilter),
          ],
        ),
      ),
    );
  }
}