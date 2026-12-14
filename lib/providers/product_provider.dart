import 'package:flutter/foundation.dart';


import '../models/product.dart';
import '../services/api_service.dart';
import '../services/product_service.dart';


class ProductProvider extends ChangeNotifier {
  final ProductService _service;
  ProductProvider(this._service);


  List<Product> _products = [];
  bool _isLoading = true; // mulai true agar spinner tampil saat pemuatan awal
  String? _error;


  List<Product> get products => _products;
  bool get isLoading => _isLoading;
  String? get error => _error;


  /// Ambil ulang daftar produk & beri tahu semua listener.
  Future<void> fetch() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _products = await _service.getProducts();
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Tidak dapat terhubung ke server.';
    }
    _isLoading = false;
    notifyListeners();
  }


  // Mutasi men-delegasikan ke service lalu memuat ulang daftar.
  // Exception dari service sengaja DIBIARKAN naik agar form bisa menampilkan pesannya.
  Future<void> create(Product product) async {
    await _service.createProduct(product);
    await fetch();
  }


  Future<void> update(int id, Product product) async {
    await _service.updateProduct(id, product);
    await fetch();
  }


  Future<void> delete(int id) async {
    await _service.deleteProduct(id);
    await fetch();
  }
}
