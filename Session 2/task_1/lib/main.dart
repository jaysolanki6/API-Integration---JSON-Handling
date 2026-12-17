
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int taps = 0;
  int? fetchedTime;

  bool isLoading = false;

  void incrementCounter() {
    setState(() {
      taps++;
    });
  }

  Future<void> loadProducts() async {
    setState(() {
      isLoading = true;
    });

    Stopwatch stopwatch = Stopwatch()..start();

    try {
      final response = await http.get(
        Uri.parse(
          'https://dummyjson.com/products?limit=30&delay=2000',
        ),
      );

      stopwatch.stop();

      if (!mounted) return;

      setState(() {
        fetchedTime = stopwatch.elapsedMilliseconds;
        isLoading = false;
      });

      debugPrint('Status Code: ${response.statusCode}');
    } catch (e) {
      stopwatch.stop();

      if (!mounted) return;

      setState(() {
        fetchedTime = stopwatch.elapsedMilliseconds;
        isLoading = false;
      });

      debugPrint('Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Counter'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: incrementCounter,
              child: Text('Taps: $taps'),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: isLoading ? null : loadProducts,
              child: const Text('Load products'),
            ),

            const SizedBox(height: 20),

            Text(
              fetchedTime == null
                  ? 'Fetched in N ms'
                  : 'Fetched in $fetchedTime ms',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            if (isLoading)
              const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
