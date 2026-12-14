import 'package:flutter/material.dart';


import 'product_list_screen.dart';
import 'profile_screen.dart';
import 'transaction_screen.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}


class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;


  // IndexedStack menjaga state tiap tab (scroll, data) saat berpindah tab
  final _pages = const [
    ProductListScreen(),
    // _TransactionTabPlaceholder(),
    TransactionScreen(),
    ProfileScreen(),
  ];


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.inventory_2_outlined),
              selectedIcon: Icon(Icons.inventory_2),
              label: 'Produk'),
          NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long),
              label: 'Transaksi'),
          NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profil'),
        ],
      ),
    );
  }
}


// class _TransactionTabPlaceholder extends StatelessWidget {
//   const _TransactionTabPlaceholder();
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Transaksi')),
//       body: const Center(child: Text('Fitur transaksi dibangun di Bab 11.')),
//     );
//   }
// }
