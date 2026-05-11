import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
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

import 'services/background_service.dart';

import 'utils/expiring_food_notification_service.dart';

Future<void> main() async {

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
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Byte',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: StreamBuilder<User?>(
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
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  final UserFoodsService _userFoodsService = UserFoodsService();
  final IngredientTypesService _ingredientTypesService = IngredientTypesService();
  final UserCustomIngredientTypesService _userCustomIngredientTypesService =
      UserCustomIngredientTypesService();
  late TabController _tabController;

  @override
  void initState() {
   super.initState();
    _tabController = TabController(length: 5, vsync: this);
    
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _setupNotifications();
    });
  }

  Future<void> _setupNotifications() async {
    // 1. Ask for permission
    bool hasPermission = await LocalNotificationService().askForPermissionAndShow() ?? false;
    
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
            PantryTab(userFoodsService: _userFoodsService),
          ],
        ),
      ),
    );
  }
}