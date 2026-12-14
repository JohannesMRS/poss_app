import 'package:flutter/material.dart';


import '../models/product.dart';
import '../utils/formatters.dart';
import 'product_form_screen.dart';


class ProductDetailScreen extends StatelessWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Produk'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Edit',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ProductFormScreen(product: product)),
              );
              // Setelah edit, tutup detail agar kembali ke daftar yang sudah segar.
              if (context.mounted) Navigator.pop(context);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(product.name,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(formatRupiah(product.price),
              style: const TextStyle(fontSize: 18, color: Colors.indigo)),
          const Divider(height: 32),
          _row('SKU', product.sku ?? '-'),
          _row('Kategori', product.category ?? '-'),
          _row('Stok', '${product.stock}'),
          _row('Status', product.isActive ? 'Aktif' : 'Nonaktif'),
          const SizedBox(height: 16),
          const Text('Deskripsi', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text((product.description?.isNotEmpty ?? false) ? product.description! : '-'),
          // Catatan: tombol HAPUS (khusus admin) akan ditambahkan di Bab 11.
        ],
      ),
    );
  }


  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            SizedBox(width: 110, child: Text(label, style: const TextStyle(color: Colors.grey))),
            Expanded(child: Text(value)),
          ],
        ),
      );
}
