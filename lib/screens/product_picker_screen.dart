import 'package:flutter/material.dart';
import 'package:provider/provider.dart';


import '../providers/cart_provider.dart';
import '../providers/product_provider.dart';
import '../utils/formatters.dart';
import '../widgets/message_view.dart';


class ProductPickerScreen extends StatefulWidget {
  const ProductPickerScreen({super.key});
  @override
  State<ProductPickerScreen> createState() => _ProductPickerScreenState();
}


class _ProductPickerScreenState extends State<ProductPickerScreen> {
  @override
  void initState() {
    super.initState();
    // Muat produk bila belum ada (biasanya sudah dimuat dari tab Produk)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final p = context.read<ProductProvider>();
      if (p.products.isEmpty) p.fetch();
    });
  }


  @override
  Widget build(BuildContext context) {
    final productProv = context.watch<ProductProvider>();
    final cart = context.watch<CartProvider>();


    return Scaffold(
      appBar: AppBar(
        title: const Text('Pilih Produk'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(child: Text('Item: ${cart.totalQuantity}')),
          ),
        ],
      ),
      body: Builder(builder: (context) {
        if (productProv.isLoading && productProv.products.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (productProv.error != null && productProv.products.isEmpty) {
          return MessageView(
            icon: Icons.error_outline,
            message: productProv.error!,
            onRetry: () => productProv.fetch(),
          );
        }
        final products = productProv.products;
        if (products.isEmpty) {
          return const MessageView(icon: Icons.inbox_outlined, message: 'Belum ada produk.');
        }
        return ListView.separated(
          itemCount: products.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, i) {
            final p = products[i];
            final inCart = cart.quantityOf(p.id!);
            final habis = p.stock <= 0;
            final penuh = inCart >= p.stock;
            return ListTile(
              enabled: !habis,
              title: Text(p.name),
              subtitle: Text('${formatRupiah(p.price)} • Stok: ${p.stock}'),
              trailing: inCart > 0
                  ? Chip(label: Text('x$inCart'))
                  : const Icon(Icons.add_circle_outline),
              onTap: () {
                if (penuh) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Stok ${p.name} tidak mencukupi.')),
                  );
                } else {
                  cart.add(p);
                }
              },
            );
          },
        );
      }),
    );
  }
}
