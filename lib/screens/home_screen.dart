import 'package:flutter/material.dart';
import 'package:provider/provider.dart';


import '../providers/auth_provider.dart';


class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});


  Future<void> _confirmLogout(BuildContext context) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Yakin ingin keluar dari aplikasi?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Logout')),
        ],
      ),
    );
    if (yes == true && context.mounted) {
      await context.read<AuthProvider>().logout();
      // AuthGate otomatis kembali ke LoginScreen
    }
  }


  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Beranda'),
        actions: [
          IconButton(
            onPressed: () => _confirmLogout(context),
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 64),
            const SizedBox(height: 12),
            Text('Halo, ${user?.name ?? '-'}',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Text('Peran: ${user?.role ?? '-'}'),
            const SizedBox(height: 12),
            const Text(
              'HomeScreen lengkap (produk / transaksi / profil)\nakan dibangun di Bab 10.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
