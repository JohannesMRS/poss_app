import 'package:flutter/material.dart';
import 'package:provider/provider.dart';


import '../models/product.dart';
import '../providers/auth_provider.dart';
import '../providers/product_provider.dart';
import '../services/api_service.dart'; // ApiException
import '../utils/formatters.dart';
import 'product_form_screen.dart';


class ProductDetailScreen extends StatelessWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});


  Future<void> _confirmDelete(BuildContext context) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Produk'),
        content: Text('Yakin ingin menghapus "${product.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yes != true || !context.mounted) return;


    try {
      await context.read<ProductProvider>().delete(product.id!);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Produk berhasil dihapus.'), backgroundColor: Colors.green),
      );
      Navigator.pop(context); // kembali ke daftar (sudah auto-update)
    } on ApiException catch (e) {
      if (!context.mounted) return;
      // Mis. 409: produk sudah tercatat dalam transaksi (dari Bab 4/6)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: Colors.red),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak dapat terhubung ke server.'), backgroundColor: Colors.red),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AuthProvider>().isAdmin;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Produk'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Edit',
            onPressed: () async {
              await Navigator.push(context,
                  MaterialPageRoute(builder: (_) => ProductFormScreen(product: product)));
              if (context.mounted) Navigator.pop(context);
            },
          ),
          // Tombol hapus HANYA muncul untuk admin (role-based UI)
          if (isAdmin)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Hapus',
              onPressed: () => _confirmDelete(context),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(product.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(formatRupiah(product.price), style: const TextStyle(fontSize: 18, color: Colors.indigo)),
          const Divider(height: 32),
          _row('SKU', product.sku ?? '-'),
          _row('Kategori', product.category ?? '-'),
          _row('Stok', '${product.stock}'),
          _row('Status', product.isActive ? 'Aktif' : 'Nonaktif'),
          const SizedBox(height: 16),
          const Text('Deskripsi', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text((product.description?.isNotEmpty ?? false) ? product.description! : '-'),
        ],
      ),
    );
  }


  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          SizedBox(width: 110, child: Text(label, style: const TextStyle(color: Colors.grey))),
          Expanded(child: Text(value)),
        ]),
      );
}
