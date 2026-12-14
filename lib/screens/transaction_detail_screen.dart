import 'package:flutter/material.dart';
import 'package:provider/provider.dart';


import '../models/transaction.dart';
import '../services/transaction_service.dart';
import '../utils/formatters.dart';


class TransactionDetailScreen extends StatefulWidget {
  final int transactionId;
  const TransactionDetailScreen({super.key, required this.transactionId});
  @override
  State<TransactionDetailScreen> createState() => _TransactionDetailScreenState();
}


class _TransactionDetailScreenState extends State<TransactionDetailScreen> {
  late final Future<Transaction> _future;


  @override
  void initState() {
    super.initState();
    // FutureBuilder cocok di sini: transaksi lampau bersifat tetap (tidak berubah)
    _future = context.read<TransactionService>().getTransaction(widget.transactionId);
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Transaksi')),
      body: FutureBuilder<Transaction>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text('Gagal memuat: ${snap.error}'));
          }
          final t = snap.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(t.invoiceNumber, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text(formatDateTime(t.createdAt), style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 4),
              Text('Kasir: ${t.user?.name ?? '-'}'),
              Text('Pelanggan: ${(t.metadata['customer_name'] as String?) ?? '-'}'),
              Text('Metode: ${(t.metadata['payment_method'] as String?) ?? '-'}'),
              const Divider(height: 32),
              const Text('Item', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              // Relasi details dari server (Bab 6)
              ...t.details.map((d) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(d.productName),
                    subtitle: Text('${d.quantity} x ${formatRupiah(d.price)}'),
                    trailing: Text(formatRupiah(d.subtotal)),
                  )),
              const Divider(height: 32),
              _row('Total', formatRupiah(t.total), bold: true),
              _row('Bayar', formatRupiah(t.paid)),
              _row('Kembalian', formatRupiah(t.change)),
            ],
          );
        },
      ),
    );
  }


  Widget _row(String label, String value, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label),
            Text(value, style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
          ],
        ),
      );
}
