import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ФЛАТТЕРИЧ ТУПА',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color.fromARGB(255, 19, 230, 12),
        ),
      ),
      home: const MyHomePage(
        title: 'ТАПАНЬЕ ХОМЯКА (БЮДЖЕТНАЯ ВЕРСИЯ)',
      ),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;
  int LAVESHKA = 0;
  int semki = 0;

  final int cenaSemki = 10;

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
  }

  void TEXTUS() {
    setState(() {
      print(
        'ВЫВОД ЛАВЭШКИ + КЭША + БАБОК С ХАМЯКА, '
        'ПОЛУЧЕНО $_counter ХАМСТЕРКОИНОВ',
      );

      LAVESHKA += _counter;
      _counter = 0;
    });
  }

  void buySemki() {
    setState(() {
      if (LAVESHKA >= cenaSemki) {
        LAVESHKA -= cenaSemki;
        semki++;

        print('КУПЛЕНА СЕМКА. ОСТАТОК: $LAVESHKA ЛАВЭШЕК');
      } else {
        print('НЕ ХВАТАЕТ ЛАВЭШЕК. НУЖНО $cenaSemki, А ЕСТЬ $LAVESHKA');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 0, 255, 55),
        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('НАТАПАН ХАМЯК:'),
            Text(
              '$_counter',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 20),
            Text('ЛАВЭШКА: $LAVESHKA'),
            Text('СЕМЕК КУПЛЕНО: $semki'),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: buySemki,
              icon: const Icon(Icons.shopping_cart),
              label: Text('Купить семку за $cenaSemki'),
            ),
            Text(
              'Остаток после покупки: '
              '${LAVESHKA >= cenaSemki ? LAVESHKA - cenaSemki : LAVESHKA}',
            ),
          ],
        ),
      ),
      floatingActionButton: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 50,
        children: [
          FloatingActionButton(
            backgroundColor: Colors.lightGreen,
            onPressed: _incrementCounter,
            tooltip: 'Increment',
            child: const Icon(Icons.add),
          ),
          ElevatedButton(
            onPressed: TEXTUS,
            child: const Icon(Icons.account_balance_wallet_rounded),
          ),
        ],
      ),
    );
  }
}