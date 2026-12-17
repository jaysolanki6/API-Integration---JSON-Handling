
import 'package:flutter/material.dart';
import 'product_api.dart';
import 'product.dart';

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
      await fetchAndPrintProducts();

      stopwatch.stop();

      if (!mounted) return;

      setState(() {
        fetchedTime = stopwatch.elapsedMilliseconds;
        isLoading = false;
      });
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

  Future<void> loadPage(int limit, int skip) async {
    try {
      await fetchProductsPage(limit: limit, skip: skip);
    } catch (e) {
      debugPrint('Error: $e');
    }
  }

  Future<void> loadTwentyProducts() async {
    try {
      List<Product> products = await fetchProducts();

      print('Total Products: ${products.length}');

      if (products.isNotEmpty) {
        print('First Product:');
        print('Title: ${products.first.title}');
        print('Price: ${products.first.price}');

        print('Last Product:');
        print('Title: ${products.last.title}');
        print('Price: ${products.last.price}');
      }
    } catch (e) {
      print('Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product API'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: incrementCounter,
                child: Text('Taps: $taps'),
              ),
              const SizedBox(height: 15),

              ElevatedButton(
                onPressed: isLoading ? null : loadProducts,
                child: const Text('Load products'),
              ),
              const SizedBox(height: 15),

              Text(
                fetchedTime == null
                    ? 'Fetched in N ms'
                    : 'Fetched in $fetchedTime ms',
              ),
              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: () => loadPage(5, 0),
                child: const Text('Page 1'),
              ),
              const SizedBox(height: 10),

              ElevatedButton(
                onPressed: () => loadPage(5, 10),
                child: const Text('Page 3'),
              ),
              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: loadTwentyProducts,
                child: const Text('Fetch 20 Products'),
              ),

              if (isLoading) const CircularProgressIndicator(),
            ],
          ),
        ),
      ),
    );
  }
}
