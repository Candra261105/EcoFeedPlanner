import 'package:flutter/material.dart';
import '../layanan/layanan_autentikasi.dart';
import '../model/model_pengguna_aplikasi.dart';

class PenyediaAutentikasi with ChangeNotifier {
  final LayananAutentikasi _authService = LayananAutentikasi();
  ModelPenggunaAplikasi? _currentUser;
  bool _isLoading = false;
  String? _error;

  ModelPenggunaAplikasi? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _currentUser != null;

  Future<void> loadCurrentUser() async {
    try {
      _currentUser = await _authService.getCurrentUser();
      notifyListeners();
    } catch (e) {
      _currentUser = null;
      notifyListeners();
    }
  }

  Future<bool> signIn(String email, String password) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final result = await _authService.signIn(email, password);

      if (result.success) {
        _currentUser = result.user;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = result.error;
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String email, String password, String name) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final result = await _authService.register(email, password, name);

      if (result.success) {
        _currentUser = result.user;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = result.error;
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _currentUser = null;
    notifyListeners();
  }

  Future<bool> updateFotoProfil(String pathFotoProfil) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final updated = await _authService.updateFotoProfil(pathFotoProfil);
      if (updated == null) {
        _error = 'Gagal menyimpan foto profil';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      _currentUser = updated;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}

typedef AuthProvider = PenyediaAutentikasi;
