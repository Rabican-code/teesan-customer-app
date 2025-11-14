import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'cart_page.dart';

class StoreProductsPage extends StatefulWidget {
  final int storeId;
  final String storeName;
  final String storeLocation;
  final String? storeImageUrl; // Added store image URL

  const StoreProductsPage({
    super.key,
    required this.storeId,
    required this.storeName,
    required this.storeLocation,
    this.storeImageUrl, // Added to constructor
  });

  @override
  State<StoreProductsPage> createState() => _StoreProductsPageState();
}

class _StoreProductsPageState extends State<StoreProductsPage> {
  final String baseUrl = 'https://api.teesan.app';
  List<Map<String, dynamic>> products = [];
  List<Map<String, dynamic>> filteredProducts = [];
  final TextEditingController _searchController = TextEditingController();
  bool isLoading = true;
  final Color orange = const Color.fromARGB(255, 221, 87, 9);
  List<Map<String, dynamic>> cart = [];

  int get cartCount =>
      cart.fold(0, (sum, item) => sum + (item['quantity'] as int));

  void addToCart(Map<String, dynamic> product) {
    setState(() {
      final index =
          cart.indexWhere((item) => item['product_id'] == product['id']);
      if (index >= 0) {
        cart[index]['quantity']++;
      } else {
        cart.add({
          'product_id': product['id'],
          'quantity': 1,
        });
      }
    });
  }

  void removeFromCart(Map<String, dynamic> product) {
    setState(() {
      final index =
          cart.indexWhere((item) => item['product_id'] == product['id']);
      if (index >= 0) {
        cart[index]['quantity'] -= 1;
        if (cart[index]['quantity'] <= 0) {
          cart.removeAt(index);
        }
      }
    });
  }

  int getQuantityInCart(Map<String, dynamic> product) {
    final index =
        cart.indexWhere((item) => item['product_id'] == product['id']);
    if (index >= 0) {
      return cart[index]['quantity'];
    }
    return 0;
  }

  @override
  void initState() {
    super.initState();
    fetchProducts();
    _searchController.addListener(() {
      filterProducts();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> fetchProducts() async {
    final url = Uri.parse('$baseUrl/api/stores/${widget.storeId}/products');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          products = List<Map<String, dynamic>>.from(data);
          filteredProducts = products;
          isLoading = false;
        });
      } else {
        throw Exception('Failed to load products');
      }
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  void filterProducts() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      filteredProducts = products.where((product) {
        final productName = product['name'].toString().toLowerCase();
        return productName.contains(query);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(),
          _buildStoreInfo(),
          _buildMenuHeader(),
          isLoading
              ? const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                )
              : _buildProductList(),
        ],
      ),
      bottomNavigationBar: _buildBottomAppBar(),
    );
  }

  SliverAppBar _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 200.0,
      floating: false,
      pinned: true,
      elevation: 0,
      backgroundColor: Colors.white,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.black),
        onPressed: () => Navigator.of(context).pop(),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.favorite_border, color: Colors.black),
          onPressed: () {},
        ),
        IconButton(
          icon: const Icon(Icons.shopping_cart_outlined, color: Colors.black),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CartPage(
                    cart: cart, products: products, storeId: widget.storeId),
              ),
            );
          },
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: widget.storeImageUrl != null
            ? Image.network(
                (widget.storeImageUrl!).startsWith('http')
                    ? widget.storeImageUrl!
                    : '$baseUrl/api/images/stores/${widget.storeImageUrl!}',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.store, size: 100, color: Colors.grey),
              )
            : const Icon(Icons.store, size: 100, color: Colors.grey),
      ),
    );
  }

  Widget _buildStoreInfo() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.storeName,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              widget.storeLocation,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Text(
                  'Open',
                  style: TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(' • ', style: TextStyle(color: Colors.grey)),
                const Text(
                  'View Timings',
                  style: TextStyle(color: Colors.blue),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.star, color: Colors.orange, size: 16),
                      Text('0', style: TextStyle(color: Colors.orange)),
                    ],
                  ),
                ),
              ],
            ),
            const Text('0.0 Ratings', style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuHeader() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Menu',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search for products...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.grey[200],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductList() {
    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        final product = filteredProducts[index];
        final imageUrl = product['product_image'] != null
            ? (product['product_image'] as String).startsWith('http')
                ? product['product_image']
                : '$baseUrl/api/images/products/${product['product_image']}'
            : null;
        final quantity = getQuantityInCart(product);
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product['name'] ?? '',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text('₹${product['price'] ?? '0'}'),
                    const Row(
                      children: [
                        Icon(Icons.star, color: Colors.amber, size: 16),
                        Text('0 (0)'),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8.0),
                    child: imageUrl != null
                        ? Image.network(
                            imageUrl,
                            width: 100,
                            height: 100,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                              width: 100,
                              height: 100,
                              color: Colors.grey[200],
                              child: const Icon(Icons.image_not_supported),
                            ),
                          )
                        : Container(
                            width: 100,
                            height: 100,
                            color: Colors.grey[200],
                            child: const Icon(Icons.image),
                          ),
                  ),
                  Positioned(
                    top: 0,
                    right: 0,
                    child: IconButton(
                      icon: const Icon(
                        Icons.favorite_border,
                        color: Colors.white,
                      ),
                      onPressed: () {},
                    ),
                  ),
                  Transform.translate(
                    offset: const Offset(0, 15),
                    child: quantity == 0
                        ? ElevatedButton(
                            onPressed: () => addToCart(product),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                                side: BorderSide(color: Colors.grey.shade300),
                              ),
                            ),
                            child: const Text(
                              'Add',
                              style: TextStyle(color: Colors.orange),
                            ),
                          )
                        : Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey.shade300),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.remove,
                                    color: Colors.orange,
                                    size: 16,
                                  ),
                                  onPressed: () => removeFromCart(product),
                                  visualDensity: VisualDensity.compact,
                                ),
                                Text(
                                  quantity.toString(),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.add,
                                    color: Colors.orange,
                                    size: 16,
                                  ),
                                  onPressed: () => addToCart(product),
                                  visualDensity: VisualDensity.compact,
                                ),
                              ],
                            ),
                          ),
                  ),
                ],
              ),
            ],
          ),
        );
      }, childCount: filteredProducts.length),
    );
  }

  Widget? _buildBottomAppBar() {
    if (cart.isEmpty) return null;
    return BottomAppBar(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ElevatedButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CartPage(
                    cart: cart, products: products, storeId: widget.storeId),
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: orange,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(
            'Proceed with $cartCount item${cartCount > 1 ? 's' : ''}',
          ),
        ),
      ),
    );
  }
}
