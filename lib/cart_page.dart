import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'order_success_page.dart';
import 'package:uuid/uuid.dart';

class CartPage extends StatefulWidget {
  final List<Map<String, dynamic>> cart;
  final List<Map<String, dynamic>> products;
  final int storeId;
  const CartPage(
      {Key? key,
      required this.cart,
      required this.products,
      required this.storeId})
      : super(key: key);

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final String baseUrl = 'https://api.teesan.app';
  late List<Map<String, dynamic>> cart;

  @override
  void initState() {
    super.initState();
    cart = widget.cart.map((item) => Map<String, dynamic>.from(item)).toList();
  }

  double getCartTotal() {
    double total = 0;
    for (var item in cart) {
      final Map<String, dynamic> prod = Map<String, dynamic>.from(
        widget.products.firstWhere(
          (p) => p['id'] == item['product_id'],
          orElse: () => {
            'id': -1,
            'name': 'Unknown item',
            'price': 0,
            'product_image': null,
          },
        ),
      );
      final double price =
          double.tryParse(prod['price']?.toString() ?? '0') ?? 0;
      total += price * (item['quantity'] as int);
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cart'),
      ),
      backgroundColor: Colors.white,
      body: cart.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 32.0),
                child: Text(
                  'No items added to cart',
                  style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                ),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ...cart.map((item) {
                    final Map<String, dynamic> prod = Map<String, dynamic>.from(
                      widget.products.firstWhere(
                        (p) => p['id'] == item['product_id'],
                        orElse: () => {
                          'id': -1,
                          'name': 'Unknown item',
                          'price': 0,
                          'product_image': null,
                        },
                      ),
                    );
                    final double price =
                        double.tryParse(prod['price']?.toString() ?? '0') ?? 0;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          prod['product_image'] != null &&
                                  prod['product_image'] != ''
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    (prod['product_image'] as String)
                                            .startsWith('http')
                                        ? prod['product_image']
                                        : '$baseUrl/api/images/products/${prod['product_image']}',
                                    width: 60,
                                    height: 60,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error,
                                            stackTrace) =>
                                        const Icon(Icons.image_not_supported,
                                            size: 60),
                                  ),
                                )
                              : const Icon(Icons.image, size: 60),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  prod['name']?.toString() ?? '',
                                  style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Text(
                                      '₹${price.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'x${item['quantity']}',
                                      style: const TextStyle(
                                          fontSize: 14, color: Colors.grey),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        '= ₹${(price * (item['quantity'] as int)).toStringAsFixed(2)}',
                                        style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.green),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey.shade300),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove),
                                  onPressed: () {
                                    setState(() {
                                      if (item['quantity'] > 1) {
                                        item['quantity'] -= 1;
                                      } else {
                                        cart.removeWhere((e) =>
                                            e['product_id'] ==
                                            item['product_id']);
                                      }
                                    });
                                  },
                                ),
                                Text('${item['quantity']}',
                                    style: const TextStyle(fontSize: 16)),
                                IconButton(
                                  icon: const Icon(Icons.add),
                                  onPressed: () {
                                    setState(() {
                                      item['quantity'] += 1;
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  const SizedBox(height: 24),
                  const Text(
                    'Delivery Type (Delivery)',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.05),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        ListTile(
                          title: const Text(
                            'Instant Delivery',
                            style: TextStyle(
                              color: Colors.orange,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          subtitle: const Text(
                            'Delivered in 30-45 minutes, or less',
                          ),
                          trailing: const Icon(
                            Icons.radio_button_checked,
                            color: Colors.orange,
                          ),
                          onTap: () {},
                        ),
                        const Divider(height: 1),
                        ListTile(
                          title: const Text(
                            'Schedule Time',
                            style: TextStyle(
                              color: Colors.orange,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          subtitle: const Text('Your preferred time'),
                          trailing: const Icon(
                            Icons.radio_button_unchecked,
                            color: Colors.grey,
                          ),
                          onTap: () {},
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Offers & Benefits',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    title: const Text('Apply Coupons'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {},
                    tileColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Bill Details',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.05),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        _billRow(
                          'Item totals',
                          '₹ ${getCartTotal().toStringAsFixed(2)}',
                        ),
                        _billRow('Delivery Fee', '₹ 29.00'),
                        _billRow('Coupon Discount', '- (₹ 0.00)',
                            isDiscount: true),
                        _billRow('Delivery Tips', '₹ 0.00'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: const [
                            Icon(Icons.money, color: Colors.purple),
                            SizedBox(width: 8),
                            Text(
                              'Cash On Delivery',
                              style: TextStyle(fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 16,
                          ),
                        ),
                        onPressed: () async {
                          if (cart.isEmpty) return;

                          final uuid = Uuid();
                          final orderId =
                              uuid.v4(); // Generates a unique order ID

                          final url = Uri.parse(
                              'https://api.teesan.app/api/create-orders');
                          final body = json.encode({
                            'order_id': orderId,
                            'user_id':
                                1, // Replace with actual user id if available
                            'store_id': widget.storeId,
                            'items': cart
                                .map(
                                  (item) => {
                                    'product_id': item['product_id'],
                                    'quantity': item['quantity'],
                                  },
                                )
                                .toList(),
                            'total': getCartTotal(),
                          });

                          final response = await http.post(
                            url,
                            headers: {'Content-Type': 'application/json'},
                            body: body,
                          );

                          if (response.statusCode == 201) {
                            setState(() {
                              cart.clear();
                            });
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(
                                builder: (context) =>
                                    OrderSuccessPage(orderId: orderId),
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Failed to place order'),
                              ),
                            );
                          }
                        },
                        child: const Text(
                          'Pay Now',
                          style: TextStyle(fontSize: 16, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }

  Widget _billRow(String label, String value, {bool isDiscount = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 16)),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              color: isDiscount ? Colors.red : Colors.black,
              fontWeight: isDiscount ? FontWeight.w500 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
