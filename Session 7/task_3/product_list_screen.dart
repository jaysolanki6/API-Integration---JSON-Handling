
import 'package:flutter/material.dart';

import '../product.dart';
import '../product_api.dart';
import '../api_client.dart';
import '../product_cache.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  List<Product> products = [];

  bool isLoading = true;

  String? errorMessage;
  String? offlineMessage;
  String searchQuery = '';
  String? updatedAt;

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  Future<void> loadProducts({bool forceRefresh = false}) async {
    setState(() {
      isLoading = true;
      errorMessage = null;
      offlineMessage = null;
    });

    try {
      List<Product> result;

      if (searchQuery.isEmpty) {
        result = await fetchProducts();
      } else {
        result = await searchProducts(
          searchQuery,
          forceRefresh: forceRefresh,
        );
      }

      if (!mounted) return;

      setState(() {
        products = result.take(20).toList();
        isLoading = false;

        if (forceRefresh) {
          updatedAt = TimeOfDay.fromDateTime(
            DateTime.now(),
          ).format(context);
        }
      });
    } on ApiException catch (e) {
      if (!mounted) return;

      final cacheKey = searchQuery.trim().toLowerCase();
      final cachedResult = ProductCache.cache[cacheKey];

      if (searchQuery.isNotEmpty && cachedResult != null) {
        final savedTime = TimeOfDay.fromDateTime(
          cachedResult.savedAt,
        ).format(context);

        setState(() {
          products = cachedResult.products.take(20).toList();
          offlineMessage =
              'Offline: showing results saved at $savedTime';
          errorMessage = null;
          isLoading = false;
          updatedAt = null;
        });
      } else {
        setState(() {
          errorMessage = e.message;
          isLoading = false;
          offlineMessage = null;
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Something went wrong. Please try again.';
        isLoading = false;
        offlineMessage = null;
      });
    }
  }

  Future<void> performSearch(String query) async {
    searchQuery = query.trim();
    updatedAt = null;

    await loadProducts();
  }

  Widget showError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.red,
              size: 70,
            ),
            const SizedBox(height: 15),
            Text(
              errorMessage ?? 'Something went wrong',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: loadProducts,
              child: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Catalogue'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: isLoading
                ? null
                : () {
                    loadProducts(forceRefresh: true);
                  },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search products...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onSubmitted: performSearch,
            ),
          ),

          if (updatedAt != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text('Updated at $updatedAt'),
            ),

          if (offlineMessage != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.orange.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                offlineMessage!,
                style: const TextStyle(
                  color: Colors.deepOrange,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ),

          Expanded(
            child: isLoading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : errorMessage != null
                    ? showError()
                    : products.isEmpty
                        ? Center(
                            child: Text(
                              'No products found for "$searchQuery"',
                            ),
                          )
                        : ListView.builder(
                            itemCount: products.length,
                            itemBuilder: (context, index) {
                              final product = products[index];

                              return Card(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                child: ListTile(
                                  leading: Image.network(
                                    product.thumbnail,
                                    width: 55,
                                    height: 55,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) {
                                      return const Icon(
                                        Icons.image_not_supported,
                                      );
                                    },
                                  ),
                                  title: Text(product.title),
                                  subtitle: Text(
                                    '₹${(product.price * 83).toStringAsFixed(2)}\n'
                                    'Category: ${product.category}',
                                  ),
                                  isThreeLine: true,
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}
