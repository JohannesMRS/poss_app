import 'package:flutter/foundation.dart';


import '../models/transaction.dart';
import '../services/api_service.dart';
import '../services/transaction_service.dart';


class TransactionProvider extends ChangeNotifier {
  final TransactionService _service;
  TransactionProvider(this._service);


  List<Transaction> _transactions = [];
  bool _isLoading = true;
  String? _error;


  List<Transaction> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get error => _error;


  Future<void> fetch() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _transactions = await _service.getTransactions();
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Tidak dapat terhubung ke server.';
    }
    _isLoading = false;
    notifyListeners();
  }
}
