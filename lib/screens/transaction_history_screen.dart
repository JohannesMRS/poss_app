import 'package:flutter/material.dart';
import 'package:provider/provider.dart';


import '../providers/transaction_provider.dart';
import '../utils/formatters.dart';
import '../widgets/message_view.dart';
import 'transaction_detail_screen.dart';


class TransactionHistoryScreen extends StatefulWidget {
  const TransactionHistoryScreen({super.key});
  @override
  State<TransactionHistoryScreen> createState() => _TransactionHistoryScreenState();
}


class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<TransactionProvider>().fetch();
    });
  }


  @override
  Widget build(BuildContext context) {
    final prov = context.watch<TransactionProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Transaksi')),
      body: Builder(builder: (context) {
        if (prov.isLoading && prov.transactions.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (prov.error != null && prov.transactions.isEmpty) {
          return MessageView(icon: Icons.error_outline, message: prov.error!, onRetry: () => prov.fetch());
        }
        return RefreshIndicator(
          onRefresh: () => context.read<TransactionProvider>().fetch(),
          child: prov.transactions.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: const [SizedBox(height: 120), MessageView(icon: Icons.receipt_long, message: 'Belum ada transaksi.')],
                )
              : ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: prov.transactions.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final t = prov.transactions[i];
                    final customer = (t.metadata['customer_name'] as String?) ?? '-';
                    return ListTile(
                      leading: const Icon(Icons.receipt_long),
                      title: Text(t.invoiceNumber),
                      subtitle: Text('${formatDateTime(t.createdAt)}  •  $customer'),
                      trailing: Text(formatRupiah(t.total), style: const TextStyle(fontWeight: FontWeight.bold)),
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => TransactionDetailScreen(transactionId: t.id))),
                    );
                  },
                ),
        );
      }),
    );
  }
}
