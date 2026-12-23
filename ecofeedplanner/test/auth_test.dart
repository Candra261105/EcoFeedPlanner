import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ecofeedplanner/layanan/layanan_api.dart';
import 'package:ecofeedplanner/layanan/layanan_autentikasi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const userJson =
      '{"id":7,"name":"Pengguna uji","email":"dummy@example.test","created_at":"2026-01-01T00:00:00.000000Z"}';

  test('Registrasi menyimpan token API, bukan kata sandi di perangkat', () async {
    SharedPreferences.setMockInitialValues({
      'ecofeed_auth_users': '[{"email":"dummy@example.test","password":"Lama123!"}]',
    });
    final client = MockClient((request) async {
      if (request.url.path.endsWith('/register')) {
        expect(request.body, contains('dummy@example.test'));
        return http.Response(
          '{"success":true,"data":{"user":$userJson,"token":"token-uji"},"message":"Registrasi berhasil"}',
          201,
        );
      }
      return http.Response('{"message":"Tidak ditemukan"}', 404);
    });

    final auth = LayananAutentikasi(api: LayananApi(client: client));
    final result =
        await auth.register('dummy@example.test', 'DummyOnly123!', 'Pengguna uji');

    expect(result.success, isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('ecofeed_token'), 'token-uji');
    expect(prefs.containsKey('ecofeed_auth_users'), isFalse);
    for (final key in prefs.getKeys()) {
      expect(prefs.get(key).toString(), isNot(contains('DummyOnly123!')));
    }
  });

  test('Sesi dipulihkan dari token lewat endpoint user yang terautentikasi', () async {
    SharedPreferences.setMockInitialValues({'ecofeed_token': 'token-uji'});
    var userRequestAuthorized = false;
    final client = MockClient((request) async {
      if (request.url.path.endsWith('/user')) {
        userRequestAuthorized = request.headers['Authorization'] == 'Bearer token-uji';
        return http.Response('{"success":true,"data":$userJson}', 200);
      }
      return http.Response('{"message":"Tidak ditemukan"}', 404);
    });

    final auth = LayananAutentikasi(api: LayananApi(client: client));
    final user = await auth.getCurrentUser();

    expect(userRequestAuthorized, isTrue);
    expect(user?.email, 'dummy@example.test');
  });

  test('Token yang ditolak server dihapus dari perangkat', () async {
    SharedPreferences.setMockInitialValues({'ecofeed_token': 'token-kedaluwarsa'});
    final client = MockClient(
        (_) async => http.Response('{"message":"Unauthenticated."}', 401));

    final auth = LayananAutentikasi(api: LayananApi(client: client));
    expect(await auth.getCurrentUser(), isNull);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('ecofeed_token'), isNull);
  });

  test('Login gagal tidak menyimpan token dan memberi pesan galat', () async {
    SharedPreferences.setMockInitialValues({});
    final client = MockClient((_) async => http.Response(
        '{"success":false,"message":"Email atau password salah"}', 401));

    final auth = LayananAutentikasi(api: LayananApi(client: client));
    final result = await auth.signIn('dummy@example.test', 'salah');

    expect(result.success, isFalse);
    expect(result.error, 'Email atau password salah');
    expect((await SharedPreferences.getInstance()).getString('ecofeed_token'), isNull);
  });

  test('Logout mencabut token di server lalu menghapusnya dari perangkat', () async {
    SharedPreferences.setMockInitialValues({'ecofeed_token': 'token-uji'});
    var revoked = false;
    final client = MockClient((request) async {
      if (request.url.path.endsWith('/logout') && request.method == 'POST') {
        revoked = request.headers['Authorization'] == 'Bearer token-uji';
        return http.Response('{"success":true,"data":null}', 200);
      }
      return http.Response('{"message":"Tidak ditemukan"}', 404);
    });

    final auth = LayananAutentikasi(api: LayananApi(client: client));
    await auth.signOut();

    expect(revoked, isTrue);
    expect((await SharedPreferences.getInstance()).getString('ecofeed_token'), isNull);
  });
}
