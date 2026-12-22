
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

import 'firebase_options.dart';

bool firebaseInitialized = false;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    firebaseInitialized = true;
    debugPrint('Firebase успешно подключён');
  } catch (e) {
    debugPrint('Ошибка подключения Firebase: $e');
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Хомяк-кликер',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
        ),
        useMaterial3: true,
      ),
      home: const LoadingScreen(),
    );
  }
}

// Данные игры
class GameData {
  final SharedPreferences preferences;
  final DatabaseReference? databaseReference;

  final int coins;
  final int clicks;
  final int totalEarned;
  final int upgradeLevel;

  GameData({
    required this.preferences,
    required this.databaseReference,
    required this.coins,
    required this.clicks,
    required this.totalEarned,
    required this.upgradeLevel,
  });
}

// Загрузка сохранения
class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> {
  late Future<GameData> gameData;

  @override
  void initState() {
    super.initState();
    gameData = loadGameData();
  }

  Future<GameData> loadGameData() async {
    final preferences = await SharedPreferences.getInstance();

    int coins = preferences.getInt('coins') ?? 0;
    int clicks = preferences.getInt('clicks') ?? 0;
    int totalEarned = preferences.getInt('totalEarned') ?? 0;
    int upgradeLevel = preferences.getInt('upgradeLevel') ?? 0;

    DatabaseReference? databaseReference;

    if (firebaseInitialized) {
      try {
        // Создаём анонимного пользователя Firebase
        UserCredential credential =
            await FirebaseAuth.instance.signInAnonymously();

        final user = credential.user!;

        // У каждого пользователя своё сохранение
        databaseReference = FirebaseDatabase.instance
            .ref('flutter_clicker/${user.uid}');

        // Загружаем данные из Firebase
        final snapshot = await databaseReference.get();

        if (snapshot.exists && snapshot.value is Map) {
          final data = Map<dynamic, dynamic>.from(
            snapshot.value as Map,
          );

          coins = (data['coins'] as num?)?.toInt() ?? coins;
          clicks = (data['clicks'] as num?)?.toInt() ?? clicks;
          totalEarned =
              (data['totalEarned'] as num?)?.toInt() ?? totalEarned;
          upgradeLevel =
              (data['upgradeLevel'] as num?)?.toInt() ?? upgradeLevel;

          debugPrint('Прогресс загружен из Firebase');
        } else {
          // Если сохранения ещё нет, отправляем локальные данные
          await databaseReference.set({
            'coins': coins,
            'clicks': clicks,
            'totalEarned': totalEarned,
            'upgradeLevel': upgradeLevel,
          });

          debugPrint('Создано новое сохранение Firebase');
        }
      } catch (e) {
        debugPrint('Ошибка работы с Firebase: $e');
        databaseReference = null;
      }
    }

    // Обновляем локальное сохранение
    await preferences.setInt('coins', coins);
    await preferences.setInt('clicks', clicks);
    await preferences.setInt('totalEarned', totalEarned);
    await preferences.setInt('upgradeLevel', upgradeLevel);

    return GameData(
      preferences: preferences,
      databaseReference: databaseReference,
      coins: coins,
      clicks: clicks,
      totalEarned: totalEarned,
      upgradeLevel: upgradeLevel,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<GameData>(
      future: gameData,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(
              child: Text('Не удалось загрузить сохранение'),
            ),
          );
        }

        return GameScreen(data: snapshot.data!);
      },
    );
  }
}

// Основной экран игры
class GameScreen extends StatefulWidget {
  final GameData data;

  const GameScreen({
    super.key,
    required this.data,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late int coins;
  late int clicks;
  late int totalEarned;
  late int upgradeLevel;

  int get pointsPerClick => upgradeLevel + 1;

  int get upgradePrice => 25 * (upgradeLevel + 1);

  @override
  void initState() {
    super.initState();

    coins = widget.data.coins;
    clicks = widget.data.clicks;
    totalEarned = widget.data.totalEarned;
    upgradeLevel = widget.data.upgradeLevel;
  }

  // Сохранение прогресса локально и в Firebase
  Future<void> saveProgress() async {
    await widget.data.preferences.setInt('coins', coins);
    await widget.data.preferences.setInt('clicks', clicks);
    await widget.data.preferences.setInt('totalEarned', totalEarned);
    await widget.data.preferences.setInt('upgradeLevel', upgradeLevel);

    final reference = widget.data.databaseReference;

    if (reference != null) {
      try {
        await reference.set({
          'coins': coins,
          'clicks': clicks,
          'totalEarned': totalEarned,
          'upgradeLevel': upgradeLevel,
        });

        debugPrint('Прогресс сохранён в Firebase');
      } catch (e) {
        debugPrint('Не удалось сохранить прогресс в Firebase: $e');
      }
    }
  }

  // Нажатие на хомяка
  void tapHamster() {
    setState(() {
      clicks++;
      coins += pointsPerClick;
      totalEarned += pointsPerClick;
    });

    saveProgress();
  }

  // Покупка улучшения
  bool buyUpgrade() {
    if (coins < upgradePrice) {
      return false;
    }

    setState(() {
      coins -= upgradePrice;
      upgradeLevel++;
    });

    saveProgress();
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Хомяк-кликер'),
        centerTitle: true,
        backgroundColor: Colors.green.shade200,
        actions: [
          IconButton(
            tooltip: 'Статистика',
            icon: const Icon(Icons.bar_chart),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => StatisticsScreen(
                    clicks: clicks,
                    totalEarned: totalEarned,
                    upgradeLevel: upgradeLevel,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Твои запасы семечек:',
                style: TextStyle(fontSize: 20),
              ),
              const SizedBox(height: 8),
              Text(
                '$coins 🌻',
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 30),

              GestureDetector(
                onTap: tapHamster,
                child: Container(
                  width: 210,
                  height: 210,
                  decoration: BoxDecoration(
                    color: Colors.orange.shade100,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.brown,
                      width: 4,
                    ),
                  ),
                  child: const Center(
                    child: Text(
                      '🐹',
                      style: TextStyle(fontSize: 115),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
              Text(
                'Нажимай на хомяка!',
                style: TextStyle(
                  fontSize: 19,
                  color: Colors.brown.shade700,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'За одно нажатие: $pointsPerClick 🌻',
                style: const TextStyle(fontSize: 17),
              ),
              const SizedBox(height: 30),

              SizedBox(
                width: 230,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.shopping_cart),
                  label: const Text('Магазин улучшений'),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ShopScreen(
                          coins: coins,
                          upgradeLevel: upgradeLevel,
                          upgradePrice: upgradePrice,
                          onBuy: buyUpgrade,
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 10),
              TextButton.icon(
                icon: const Icon(Icons.bar_chart),
                label: const Text('Посмотреть статистику'),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => StatisticsScreen(
                        clicks: clicks,
                        totalEarned: totalEarned,
                        upgradeLevel: upgradeLevel,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Экран магазина
class ShopScreen extends StatefulWidget {
  final int coins;
  final int upgradeLevel;
  final int upgradePrice;
  final bool Function() onBuy;

  const ShopScreen({
    super.key,
    required this.coins,
    required this.upgradeLevel,
    required this.upgradePrice,
    required this.onBuy,
  });

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  late int currentCoins;
  late int currentLevel;
  late int currentPrice;

  @override
  void initState() {
    super.initState();
    currentCoins = widget.coins;
    currentLevel = widget.upgradeLevel;
    currentPrice = widget.upgradePrice;
  }

  void purchase() {
    if (widget.onBuy()) {
      setState(() {
        currentCoins -= currentPrice;
        currentLevel++;
        currentPrice = 25 * (currentLevel + 1);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Улучшение успешно куплено!'),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Недостаточно семечек!'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Магазин'),
        backgroundColor: Colors.green.shade200,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.upgrade,
                size: 80,
                color: Colors.green,
              ),
              const SizedBox(height: 20),
              const Text(
                'Улучшение нажатия',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 15),
              Text(
                'Текущий уровень: $currentLevel',
                style: const TextStyle(fontSize: 18),
              ),
              Text(
                'Семечек: $currentCoins 🌻',
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 15),
              Text(
                'Следующее улучшение: $currentPrice 🌻',
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 20),
              Text(
                'После покупки за одно нажатие будет '
                '${currentLevel + 2} семечек.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 25),
              ElevatedButton.icon(
                onPressed: purchase,
                icon: const Icon(Icons.shopping_bag),
                label: Text('Купить за $currentPrice 🌻'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Экран статистики
class StatisticsScreen extends StatelessWidget {
  final int clicks;
  final int totalEarned;
  final int upgradeLevel;

  const StatisticsScreen({
    super.key,
    required this.clicks,
    required this.totalEarned,
    required this.upgradeLevel,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Статистика'),
        backgroundColor: Colors.green.shade200,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.analytics,
                size: 80,
                color: Colors.green,
              ),
              const SizedBox(height: 25),
              statisticItem('Всего нажатий', '$clicks'),
              statisticItem('Всего заработано', '$totalEarned 🌻'),
              statisticItem('Уровень улучшений', '$upgradeLevel'),
              const SizedBox(height: 25),
              const Text(
                'Продолжай собирать семечки!',
                style: TextStyle(fontSize: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget statisticItem(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(fontSize: 17)),
          Text(
            value,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
