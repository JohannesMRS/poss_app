import 'package:flutter/material.dart';
import 'package:provider/provider.dart';


import '../providers/cart_provider.dart';
import '../utils/formatters.dart';
import 'checkout_screen.dart';
import 'product_picker_screen.dart';
import 'transaction_history_screen.dart';


class TransactionScreen extends StatelessWidget {
  const TransactionScreen({super.key});


  void _openPicker(BuildContext context) => Navigator.push(
      context, MaterialPageRoute(builder: (_) => const ProductPickerScreen()));


  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaksi Baru'),
        actions: [
          IconButton(
            tooltip: 'Tambah produk',
            icon: const Icon(Icons.add_shopping_cart),
            onPressed: () => _openPicker(context),
          ),
          IconButton(
            tooltip: 'Riwayat',
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const TransactionHistoryScreen())),
          ),
          if (!cart.isEmpty)
            IconButton(
              tooltip: 'Kosongkan keranjang',
              icon: const Icon(Icons.delete_sweep),
              onPressed: cart.clear,
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: cart.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.shopping_cart_outlined, size: 64, color: Colors.grey),
                        const SizedBox(height: 12),
                        const Text('Keranjang masih kosong.'),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: () => _openPicker(context),
                          icon: const Icon(Icons.add),
                          label: const Text('Tambah Produk'),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    itemCount: cart.items.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, i) {
                      final item = cart.items[i];
                      return ListTile(
                        title: Text(item.product.name),
                        subtitle: Text(
                            '${formatRupiah(item.product.price)}  •  Subtotal: ${formatRupiah(item.subtotal)}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: () => cart.decrement(item.product.id!),
                            ),
                            Text('${item.quantity}',
                                style: const TextStyle(fontWeight: FontWeight.bold)),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: () => cart.increment(item.product.id!),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          if (!cart.isEmpty)
            Material(
              elevation: 8,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SafeArea(
                  top: false,
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('Total', style: TextStyle(color: Colors.grey)),
                            Text(formatRupiah(cart.total),
                                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: () => Navigator.push(context,
                            MaterialPageRoute(builder: (_) => const CheckoutScreen())),
                        icon: const Icon(Icons.payment),
                        label: const Text('Bayar'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
