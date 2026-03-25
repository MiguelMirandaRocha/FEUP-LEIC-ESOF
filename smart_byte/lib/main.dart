import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/calendar_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'components/barCodeScanner.dart';
import 'components/add_product_by_search.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'components/auth-page.dart';
import 'firebase_options.dart';
import 'models/predefined_food.dart';
import 'services/user_foods_service.dart';
import 'screens/recipe_suggestions_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }
  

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
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          if (snapshot.hasData) {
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
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _addPredefinedFoodManual(PredefinedFood food, String? brand, String expiryDate, int quantity) async {
    try {
      await _userFoodsService.addPredefinedFood(
        food: food,
        brand: brand,
        expiryDate: expiryDate,
        quantity: quantity,
        source: 'manual',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Alimento adicionado com sucesso!'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao adicionar: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _addPredefinedFoodFromScan(
    PredefinedFood food,
    String? brand,
    String expiryDate,
    int quantity,
    String? barcode,
    String? imageUrl,
    Map<String, dynamic>? sourceProductData,
  ) async {
    try {
      await _userFoodsService.addPredefinedFood(
        food: food,
        brand: brand,
        expiryDate: expiryDate,
        quantity: quantity,
        barcode: barcode,
        imageFrontUrl: imageUrl,
        sourceProductData: sourceProductData,
        source: 'scan',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Alimento adicionado com sucesso!'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao adicionar: $e'), backgroundColor: Colors.red),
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
          isScrollable: true,
          tabs: const [
            Tab(icon: Icon(Icons.qr_code_scanner), text: 'Scanner'),
            Tab(icon: Icon(Icons.search), text: 'Pesquisar'),
            Tab(icon: Icon(Icons.calendar_month), text: 'Calendar'),
            Tab(icon: Icon(Icons.restaurant_menu), text: 'Receitas'),
          ],
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: BarCode(onAddToMyFoods: _addPredefinedFoodFromScan),
                  ),
                ),
                SingleChildScrollView(
                  child: AddProductBySearch(onAddPredefinedFood: _addPredefinedFoodManual),
                ),
                const CalendarBody(),
                const RecipeSuggestionsScreen(),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'Os teus alimentos',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _userFoodsService.watchFoods(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text('Erro: ${snapshot.error}'),
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snapshot.data?.docs ?? [];
                if (docs.isEmpty) {
                  return const Center(
                    child: Text(
                      'Ainda não tens alimentos. Usa o Scanner ou Pesquisar para adicionar.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final d = doc.data();
                  final name = d['name'] as String? ??
                      d['genericName'] as String? ??
                      d['productName'] as String? ??
                      'Sem nome';
                  final brand = d['brand'] as String? ?? d['brands'] as String? ?? '';
                  final tags = (d['tags'] as List?)?.map((e) => e.toString()).toList() ?? const <String>[];
                  // Each item is stored as its own document (quantity=1 implied).
                    final imageUrl = d['imageFrontUrl'] as String?;
                    final expiryDate = d['expiryDate'] as String?;
                    final addedAt = d['addedAt'] as Timestamp?;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: imageUrl != null && imageUrl.isNotEmpty
                            ? Image.network(
                                imageUrl,
                                width: 56,
                                height: 56,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => const Icon(Icons.fastfood, size: 40),
                              )
                            : const Icon(Icons.fastfood, size: 40),
                        title: Text(name),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                          if (brand.isNotEmpty) Text('Marca: $brand'),
                          if (tags.isNotEmpty)
                            Text(
                              'Tags: ${tags.join(', ')}',
                              style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                            ),
                            Text(
                              expiryDate != null && expiryDate.isNotEmpty
                                  ? 'Validade: $expiryDate'
                                  : 'Validade: não disponível na API',
                              style: TextStyle(
                                fontSize: 12,
                                fontStyle: expiryDate == null ? FontStyle.italic : FontStyle.normal,
                                color: Colors.grey[600],
                              ),
                            ),
                            if (addedAt != null)
                              Text(
                                'Adicionado: ${_formatDate(addedAt)}',
                                style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                              ),
                          ],
                        ),
                        isThreeLine: true,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(Timestamp t) {
    final d = t.toDate();
    return '${d.day}/${d.month}/${d.year}';
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  static const _titles = ['Smart Byte', 'Meal Planner'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(_titles[_selectedIndex]),
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: const [
          HomeBody(),
          CalendarBody(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) => setState(() => _selectedIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(
              icon: Icon(Icons.calendar_month), label: 'Calendar'),
        ],
      ),
    );
  }
}