import '../model/model_pengguna_aplikasi.dart';
import 'layanan_api.dart';
import 'penyimpanan_data_lokal.dart';

class AuthResult {
  final bool success;
  final ModelPenggunaAplikasi? user;
  final String? error;

  const AuthResult({required this.success, this.user, this.error});
}

class LayananAutentikasi {
  LayananAutentikasi({LayananApi? api}) : _api = api ?? LayananApi();

  final LayananApi _api;
  static ModelPenggunaAplikasi? _currentUser;

  /// Menghapus sisa penyimpanan autentikasi lokal versi lama yang memuat kata sandi.
  Future<void> _purgeLegacyCredentials() async {
    for (final key in [
      'ecofeed_auth_users',
      'ecofeed_current_user',
      'ecofeed_api_token',
    ]) {
      await PenyimpananDataLokal.instance.remove(key);
    }
  }

  Future<ModelPenggunaAplikasi?> getCurrentUser() async {
    await _purgeLegacyCredentials();
    if (await _api.getToken() == null) return null;
    try {
      final response = await _api.handleResponse(await _api.get('user'));
      final data = response['data'] as Map<String, dynamic>;
      _currentUser = ModelPenggunaAplikasi.fromJson(data);
      return _currentUser;
    } catch (_) {
      _currentUser = null;
      return null;
    }
  }

  Future<String?> getToken() => _api.getToken();

  Future<AuthResult> _authenticate(
      String path, Map<String, dynamic> credentials) async {
    await _purgeLegacyCredentials();
    try {
      final response =
          await _api.handleResponse(await _api.post(path, credentials));
      final data = response['data'] as Map<String, dynamic>;
      final user =
          ModelPenggunaAplikasi.fromJson(data['user'] as Map<String, dynamic>);
      await _api.saveToken(data['token'] as String);
      _currentUser = user;
      return AuthResult(success: true, user: user);
    } on Exception catch (error) {
      final message = error.toString().replaceFirst('Exception: ', '');
      return AuthResult(
        success: false,
        error: message.isEmpty
            ? 'Tidak dapat terhubung ke server. Coba lagi.'
            : message,
      );
    }
  }

  Future<AuthResult> signIn(String email, String password) =>
      _authenticate('login', {'email': email.trim(), 'password': password});

  Future<AuthResult> register(String email, String password, String name) =>
      _authenticate('register', {
        'email': email.trim(),
        'password': password,
        'name': name.trim(),
      });

  Future<void> signOut() async {
    // Bila pencabutan token di server gagal, pesan galat diteruskan ke pemanggil
    // agar pengguna tidak mengira sesi sudah berakhir.
    await _api.handleResponse(await _api.post('logout', {}));
    await _api.deleteToken();
    _currentUser = null;
    await _purgeLegacyCredentials();
  }

  Future<ModelPenggunaAplikasi?> updateFotoProfil(String pathFotoProfil) async {
    _currentUser = _currentUser?.copyWith(pathFotoProfil: pathFotoProfil);
    return _currentUser;
  }

  Future<bool> isAuthenticated() async =>
      await getToken() != null && _currentUser != null;
}

typedef AuthService = LayananAutentikasi;
