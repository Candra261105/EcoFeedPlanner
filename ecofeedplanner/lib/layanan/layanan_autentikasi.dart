import '../model/model_pengguna_aplikasi.dart';
import 'penyimpanan_data_lokal.dart';

class AuthResult {
  final bool success;
  final ModelPenggunaAplikasi? user;
  final String? error;

  const AuthResult({required this.success, this.user, this.error});
}

class LayananAutentikasi {
  static const String _authUsersKey = 'ecofeed_auth_users';
  static const String _currentUserKey = 'ecofeed_current_user';
  static const String _tokenKey = 'ecofeed_token';

  Future<ModelPenggunaAplikasi?> getCurrentUser() async {
    final data = await PenyimpananDataLokal.instance.readJsonMap(_currentUserKey);
    if (data == null) return null;
    return ModelPenggunaAplikasi.fromJson(data);
  }

  Future<String?> getToken() async {
    final token = await PenyimpananDataLokal.instance.readJsonMap(_tokenKey);
    return token?['value']?.toString();
  }

  Future<AuthResult> signIn(String email, String password) async {
    final records = await PenyimpananDataLokal.instance.readJsonList(_authUsersKey);
    final match = records.cast<Map<String, dynamic>>().where((record) {
      return record['email']?.toString().toLowerCase() == email.toLowerCase() &&
          record['password']?.toString() == password;
    }).toList();

    if (match.isEmpty) {
      return const AuthResult(
        success: false,
        error: 'Email atau password salah',
      );
    }

    final user = ModelPenggunaAplikasi.fromJson(match.first['user'] as Map<String, dynamic>);
    await PenyimpananDataLokal.instance.writeJsonMap(_currentUserKey, user.toJson());
    await PenyimpananDataLokal.instance.writeJsonMap(_tokenKey, {
      'value': 'local-${user.id}-${DateTime.now().millisecondsSinceEpoch}',
    });

    return AuthResult(success: true, user: user);
  }

  Future<AuthResult> register(
    String email,
    String password,
    String name,
  ) async {
    final records = await PenyimpananDataLokal.instance.readJsonList(_authUsersKey);
    final exists = records.any((record) =>
        record['email']?.toString().toLowerCase() == email.toLowerCase());

    if (exists) {
      return const AuthResult(
        success: false,
        error: 'Email sudah terdaftar',
      );
    }

    final user = ModelPenggunaAplikasi(
      id: DateTime.now().millisecondsSinceEpoch,
      name: name,
      email: email,
      createdAt: DateTime.now(),
    );

    records.add({
      'email': email,
      'password': password,
      'user': user.toJson(),
    });

    await PenyimpananDataLokal.instance.writeJsonList(_authUsersKey, records);
    await PenyimpananDataLokal.instance.writeJsonMap(_currentUserKey, user.toJson());
    await PenyimpananDataLokal.instance.writeJsonMap(_tokenKey, {
      'value': 'local-${user.id}-${DateTime.now().millisecondsSinceEpoch}',
    });

    return AuthResult(success: true, user: user);
  }

  Future<void> signOut() async {
    await PenyimpananDataLokal.instance.remove(_currentUserKey);
    await PenyimpananDataLokal.instance.remove(_tokenKey);
  }

  Future<ModelPenggunaAplikasi?> updateFotoProfil(String pathFotoProfil) async {
    final current = await getCurrentUser();
    if (current == null) return null;

    final updated = current.copyWith(pathFotoProfil: pathFotoProfil);
    final records = await PenyimpananDataLokal.instance.readJsonList(_authUsersKey);
    for (var i = 0; i < records.length; i++) {
      if (records[i]['email']?.toString().toLowerCase() == updated.email.toLowerCase()) {
        records[i] = {
          ...records[i],
          'user': updated.toJson(),
        };
        break;
      }
    }

    await PenyimpananDataLokal.instance.writeJsonList(_authUsersKey, records);
    await PenyimpananDataLokal.instance.writeJsonMap(_currentUserKey, updated.toJson());
    return updated;
  }

  Future<bool> isAuthenticated() async {
    return await getCurrentUser() != null;
  }
}

typedef AuthService = LayananAutentikasi;
