import 'package:flutter/material.dart';
import 'package:provider/provider.dart';


import '../models/product.dart';
import '../providers/product_provider.dart';
import '../utils/formatters.dart';
import '../widgets/message_view.dart';
import 'product_detail_screen.dart';
import 'product_form_screen.dart';


class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});
  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}


class _ProductListScreenState extends State<ProductListScreen> {
  @override
  void initState() {
    super.initState();
    // Muat data pertama kali SETELAH frame pertama, agar aman dari
    // "notifyListeners dipanggil saat build".
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ProductProvider>().fetch();
    });
  }


  Future<void> _openForm({Product? product}) async {
    await Navigator.push(context,
        MaterialPageRoute(builder: (_) => ProductFormScreen(product: product)));
    // Tidak perlu cek nilai kembalian — daftar otomatis ter-update via provider.
  }


  Future<void> _openDetail(Product product) async {
    await Navigator.push(context,
        MaterialPageRoute(builder: (_) => ProductDetailScreen(product: product)));
  }


  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>(); // dengarkan perubahan
    return Scaffold(
      appBar: AppBar(title: const Text('Produk')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
      body: _buildBody(provider),
    );
  }


  Widget _buildBody(ProductProvider provider) {
    // 1) LOADING AWAL (belum ada data sama sekali)
    if (provider.isLoading && provider.products.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    // 2) ERROR saat belum ada data
    if (provider.error != null && provider.products.isEmpty) {
      return MessageView(
        icon: Icons.error_outline,
        message: 'Gagal memuat produk.\n${provider.error}',
        onRetry: () => provider.fetch(),
      );
    }
    // 3) DATA (atau kosong) — selalu bisa ditarik untuk refresh
    return RefreshIndicator(
      onRefresh: () => context.read<ProductProvider>().fetch(),
      child: provider.products.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 120),
                MessageView(icon: Icons.inbox_outlined, message: 'Belum ada produk.'),
              ],
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: provider.products.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final p = provider.products[i];
                return ListTile(
                  leading: CircleAvatar(
                      child: Text(p.name.isNotEmpty ? p.name[0].toUpperCase() : '?')),
                  title: Text(p.name),
                  subtitle: Text('${p.category ?? '-'} • Stok: ${p.stock}'),
                  trailing: Text(formatRupiah(p.price),
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  onTap: () => _openDetail(p),
                );
              },
            ),
    );
  }
}
