import 'package:flutter/material.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});
  final Color orange = const Color.fromARGB(255, 221, 87, 9);

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  int selectedTab = 0; // 0 = Stores, 1 = Items

  @override
  Widget build(BuildContext context) {
    final Color orange = const Color.fromARGB(255, 221, 87, 9);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // 🧡 Header
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Your Favourites, All in One Place',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),

            // 🗂️ Tabs
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                tabButton('Favourite Stores', 0, orange),
                const SizedBox(width: 12),
                tabButton('Favourite Items', 1, orange),
              ],
            ),

            const SizedBox(height: 32),

            // 📭 Empty state
            Expanded(
              child: Center(
                child: Text(
                  selectedTab == 0
                      ? 'Favourite stores not found.'
                      : 'Favourite items not found.',
                  style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                ),
              ),
            ),
          ],
        ),
      ),

      //  Floating call button
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        onPressed: () {
          // TODO: Implement call action
        },
        child: const Icon(Icons.phone),
      ),
    );
  }

  Widget tabButton(String label, int index, Color activeColor) {
    final bool isSelected = selectedTab == index;
    return GestureDetector(
      onTap: () => setState(() => selectedTab = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.grey[200] : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? activeColor : Colors.grey,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
