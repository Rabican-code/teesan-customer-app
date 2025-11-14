import 'package:flutter/material.dart';
import 'home.dart';
import 'favorites.dart';
import 'wallet.dart';
import 'orders.dart';
import 'profile.dart';

final ValueNotifier<int> tabIndexNotifier = ValueNotifier(0);

class MainNavigation extends StatelessWidget {
  const MainNavigation({super.key});

  final Color orange = const Color.fromARGB(255, 221, 87, 9);

  static const List<Widget> pages = [
    HomePage(),
    FavoritesPage(),
    WalletPage(),
    OrdersPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ValueListenableBuilder<int>(
        valueListenable: tabIndexNotifier,
        builder: (context, value, _) {
          return IndexedStack(index: value, children: pages);
        },
      ),
      bottomNavigationBar: ValueListenableBuilder<int>(
        valueListenable: tabIndexNotifier,
        builder: (context, value, _) {
          return BottomNavigationBar(
            currentIndex: value,
            onTap: (index) => tabIndexNotifier.value = index,
            selectedItemColor: orange,
            unselectedItemColor: Colors.grey,
            type: BottomNavigationBarType.fixed,
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
              BottomNavigationBarItem(
                  icon: Icon(Icons.favorite), label: 'Favourites'),
              BottomNavigationBarItem(
                  icon: Icon(Icons.wallet), label: 'Wallet'),
              BottomNavigationBarItem(
                  icon: Icon(Icons.receipt), label: 'Orders'),
              BottomNavigationBarItem(
                  icon: Icon(Icons.person), label: 'Profile'),
            ],
          );
        },
      ),
    );
  }
}
