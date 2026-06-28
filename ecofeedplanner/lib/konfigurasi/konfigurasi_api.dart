class KonfigurasiApi {
  static const bool useMockBackend = true;
  static const String baseUrl = 'http://127.0.0.1:8000/api';
  static const String materialsEndpoint =
      'https://raw.githubusercontent.com/example/ecofeed-planner-data/main/materials.json';

  static const Duration timeout = Duration(seconds: 30);

  static const Map<String, String> defaultHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
}

typedef ApiConfig = KonfigurasiApi;
