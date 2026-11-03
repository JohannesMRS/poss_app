import 'package:flutter/foundation.dart';

import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';


// tiga kemungiknan status login
enum AuthStatus{unknown, authenticated, unauthenticated}

class AuthProvider extends ChangeNotifier{
  final AuthService _authService;
  AuthProvider (this._authService);


  AuthStatus _status = AuthStatus.unknown;
  User? _user;
  bool _isLoading = false;
  String? _errorMessage;

  // batasan agar UI tidak mengubah state
  AuthStatus get status => _status;
  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAdmin => _user?.isAdmin ?? false;

  void _setLoading(bool value){
    _isLoading = value;
    notifyListeners();
  }

  Future<void> checkAuth() async {
    if (!await _authService.hasToken()) {
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return;
    }
    try {
      _user = await _authService.getUser();
      _status = AuthStatus.authenticated;
    } catch (_) {
      await _authService.forgetToken();
      _user = null;
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }


  Future<bool> login(String email, String password) async{
    _setLoading(true);

    try{
      _user = await _authService.login(email:email, password: password);
      _status = AuthStatus.authenticated;
      _errorMessage = null;
      _setLoading(false);
      return true;
    } on ApiException catch(e){
      _errorMessage = e.message;
      _setLoading(false);
      return false;
    }catch(e){
      _errorMessage = 'Tidak dapat terhubung ke server';
      _setLoading(false);
      return false;
    }
  }

  Future<bool> register(String name, String email, String password) async {
    _setLoading(true);

    try{
      _user = await _authService.register(name: name, email: email, password: password);
      _status = AuthStatus.authenticated;
      _errorMessage = null;
      _setLoading(false);
      return true;
    }on ApiException catch(e){
      _errorMessage = e.message;
      _setLoading(false);
      return false;
    }catch(e){
      _errorMessage = 'Tidak dapat terhubung ke server';
      _setLoading(false);
      return false;
    }
  }

  Future<void> logout()async{
    await _authService.logout();
    _user = null;
    _status = AuthStatus.unauthenticated;
    _errorMessage = null;
    notifyListeners();
  }

}