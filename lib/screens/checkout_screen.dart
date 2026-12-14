import 'package:flutter/material.dart';
import 'package:pos_backend/widgets/max_width_box.dart';
import 'package:provider/provider.dart';


import '../models/transaction.dart';
import '../providers/cart_provider.dart';
import '../providers/product_provider.dart';
import '../providers/transaction_provider.dart';
import '../services/api_service.dart'; // ApiException
import '../utils/formatters.dart';


class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});
  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}


class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _paidC = TextEditingController();
  final _customerC = TextEditingController();
  String _method = 'cash';
  bool _processing = false;
  late final double _total;


  @override
  void initState() {
    super.initState();
    _total = context.read<CartProvider>().total; // total dikunci saat masuk checkout
    _paidC.text = _total.toStringAsFixed(0);      // prefill nominal pas
  }


  @override
  void dispose() {
    _paidC.dispose();
    _customerC.dispose();
    super.dispose();
  }


  Future<void> _pay() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _processing = true);


    final cart = context.read<CartProvider>();
    try {
      final trx = await cart.checkout(
        paid: double.parse(_paidC.text),
        paymentMethod: _method,
        customerName: _customerC.text.trim().isEmpty ? null : _customerC.text.trim(),
      );
      if (!mounted) return;


      // Refresh data server yang terpengaruh
      context.read<ProductProvider>().fetch();       // stok berkurang
      context.read<TransactionProvider>().fetch();   // riwayat bertambah


      await _showSuccess(trx);
      if (!mounted) return;
      Navigator.pop(context); // kembali ke TransactionScreen (keranjang kosong)
    } on ApiException catch (e) {
      if (!mounted) return;
      // Mis. 422 "Stok ... tidak mencukupi." dari server (Bab 6)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: Colors.red),
      );
      setState(() => _processing = false);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak dapat terhubung ke server.'), backgroundColor: Colors.red),
      );
      setState(() => _processing = false);
    }
  }


  Future<void> _showSuccess(Transaction trx) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('Transaksi Berhasil'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Invoice: ${trx.invoiceNumber}'),
            const SizedBox(height: 4),
            Text('Total: ${formatRupiah(trx.total)}'),
            Text('Bayar: ${formatRupiah(trx.paid)}'),
            Text('Kembalian: ${formatRupiah(trx.change)}',
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Selesai')),
        ],
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pembayaran')),
      body: MaxWidthBox(
          child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: ListTile(
                    title: const Text('Total Belanja'),
                    trailing: Text(formatRupiah(_total),
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _paidC,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                      labelText: 'Jumlah Bayar *', prefixText: 'Rp ', border: OutlineInputBorder()),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Jumlah bayar wajib diisi';
                    final n = num.tryParse(v);
                    if (n == null) return 'Harus berupa angka';
                    if (n < _total) return 'Jumlah bayar kurang dari total';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _method,
                  decoration: const InputDecoration(labelText: 'Metode Bayar', border: OutlineInputBorder()),
                  items: const [
                    DropdownMenuItem(value: 'cash', child: Text('Tunai')),
                    DropdownMenuItem(value: 'qris', child: Text('QRIS')),
                    DropdownMenuItem(value: 'debit', child: Text('Debit')),
                    DropdownMenuItem(value: 'transfer', child: Text('Transfer')),
                  ],
                  onChanged: (v) => setState(() => _method = v ?? 'cash'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _customerC,
                  decoration: const InputDecoration(
                      labelText: 'Nama Pelanggan (opsional)', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _processing ? null : _pay,
                  icon: _processing
                      ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.check),
                  label: Text(_processing ? 'Memproses...' : 'Bayar Sekarang'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
