import 'package:flutter/foundation.dart';


import '../models/product.dart';
import '../models/transaction.dart';
import '../services/transaction_service.dart';


/// Satu baris di keranjang.
class CartItem {
  final Product product;
  int quantity;
  CartItem({required this.product, this.quantity = 1});


  double get subtotal => product.price * quantity;
}


class CartProvider extends ChangeNotifier {
  final TransactionService _service;
  CartProvider(this._service);


  // key = product.id, agar mudah cek & ubah quantity
  final Map<int, CartItem> _items = {};


  List<CartItem> get items => _items.values.toList();
  bool get isEmpty => _items.isEmpty;
  int get totalQuantity => _items.values.fold(0, (sum, e) => sum + e.quantity);
  double get total => _items.values.fold(0.0, (sum, e) => sum + e.subtotal);


  int quantityOf(int productId) => _items[productId]?.quantity ?? 0;


  /// Tambah 1 item (batasi agar tidak melebihi stok — penjaga UX).
  void add(Product product) {
    final id = product.id!;
    final current = _items[id];
    if (current != null) {
      if (current.quantity < product.stock) current.quantity++;
    } else if (product.stock > 0) {
      _items[id] = CartItem(product: product);
    }
    notifyListeners();
  }


  void increment(int productId) {
    final item = _items[productId];
    if (item != null && item.quantity < item.product.stock) {
      item.quantity++;
      notifyListeners();
    }
  }


  void decrement(int productId) {
    final item = _items[productId];
    if (item == null) return;
    item.quantity--;
    if (item.quantity <= 0) _items.remove(productId); // habis → keluar dari keranjang
    notifyListeners();
  }


  void remove(int productId) {
    _items.remove(productId);
    notifyListeners();
  }


  void clear() {
    _items.clear();
    notifyListeners();
  }


  /// Checkout → simpan transaksi ke server. Exception dibiarkan naik ke UI.
  Future<Transaction> checkout({
    required double paid,
    String paymentMethod = 'cash',
    String? customerName,
  }) async {
    final payload = _items.values
        .map((e) => {'product_id': e.product.id, 'quantity': e.quantity})
        .toList();


    final trx = await _service.createTransaction(
      items: payload,
      paid: paid,
      paymentMethod: paymentMethod,
      customerName: customerName,
    );


    clear(); // sukses → kosongkan keranjang
    return trx;
  }
}
