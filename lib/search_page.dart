import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'store_products.dart';

const String baseUrl = "https://api.teesan.app";

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  _SearchPageState createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController = TextEditingController();
  List<dynamic> _stores = [];
  List<dynamic> _products = [];
  bool _isLoading = false;
  String _error = '';

  Future<void> _performSearch(String query) async {
    if (query.isEmpty) {
      setState(() {
        _stores = [];
        _products = [];
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final response =
          await http.get(Uri.parse('$baseUrl/api/search?q=$query'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _stores = data['stores'];
          _products = data['products'];
        });
      } else {
        setState(() {
          _error = 'Failed to load search results';
        });
      }
    } catch (e) {
      setState(() {
        _error = 'An error occurred: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Widget _buildStoreCard(Map<String, dynamic> store) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        leading: store['store_image'] != null
            ? Image.network(
                '$baseUrl/api/images/stores/${store['store_image']}',
                width: 50,
                height: 50,
                fit: BoxFit.cover,
              )
            : const Icon(Icons.store, size: 40),
        title: Text(store['name']),
        subtitle: Text(store['address'] ?? 'No address'),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => StoreProductsPage(
                storeId: store['id'],
                storeName: store['name'],
                storeLocation: store['address'] ?? '',
                storeImageUrl: store['store_image'],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProductCard(Map<String, dynamic> product) {
    final store = product['stores'] != null && product['stores'].isNotEmpty
        ? product['stores'][0]
        : null;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        leading: product['product_image'] != null
            ? Image.network(
                '$baseUrl/api/images/products/${product['product_image']}',
                width: 50,
                height: 50,
                fit: BoxFit.cover,
              )
            : const Icon(Icons.fastfood, size: 40),
        title: Text(product['name']),
        subtitle: Text(
            'Price: \$${product['price']} - ${store != null ? store['name'] : 'Store unavailable'}'),
        onTap: () {
          if (store != null) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => StoreProductsPage(
                  storeId: store['id'],
                  storeName: store['name'],
                  storeLocation: store['address'] ?? '',
                  storeImageUrl: store['store_image'],
                ),
              ),
            );
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Search'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Search for stores and products...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: _performSearch,
            ),
            const SizedBox(height: 20),
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else if (_error.isNotEmpty)
              Center(
                  child:
                      Text(_error, style: const TextStyle(color: Colors.red)))
            else if (_stores.isEmpty &&
                _products.isEmpty &&
                _searchController.text.isNotEmpty)
              const Center(child: Text('No results found.'))
            else
              Expanded(
                child: ListView(
                  children: [
                    if (_stores.isNotEmpty) ...[
                      Text('Stores',
                          style: Theme.of(context).textTheme.titleLarge),
                      ..._stores.map((store) => _buildStoreCard(store)),
                    ],
                    if (_products.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.only(top: 16.0),
                        child: Text('Products',
                            style: Theme.of(context).textTheme.titleLarge),
                      ),
                      ..._products.map((product) => _buildProductCard(product)),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
