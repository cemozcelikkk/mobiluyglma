import 'package:flutter/foundation.dart';

/// Backend REST API bağlantı adresini tek bir noktadan yöneten yapılandırma sınıfı.
class ApiConfig {
  /// Fiziksel bir telefonla yerel Wi-Fi ağında test yapacaksanız bilgisayarınızın
  /// IPv4 adresini buraya yazabilirsiniz. Örn: 'http://192.168.1.42:8000/api'
  /// Boş bırakıldığında platforma göre emülatör veya localhost adresi otomatik seçilir.
  static const String customServerUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  /// Çalışılan platforma göre doğru API kök adresini döner.
  static String get baseUrl {
    if (customServerUrl.trim().isNotEmpty) {
      return customServerUrl.trim();
    }

    // Web tarayıcısında (Chrome/Edge) localhost kullanılır.
    if (kIsWeb) {
      return 'http://127.0.0.1:8000/api';
    }

    // Android Emülatörü kendi 'localhost'unu telefonun kendisi sanır.
    // Bilgisayardaki Django sunucusuna erişmek için özel '10.0.2.2' köprüsü kullanılır.
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api';
    }

    // Windows, macOS, Linux masaüstü ve iOS Simülatörü için localhost
    return 'http://127.0.0.1:8000/api';
  }

  /// Kişi uç noktası: /api/persons
  static String get personsEndpoint => '$baseUrl/persons';

  /// Tekil kişi uç noktası: /api/persons/{id}
  static String personDetailEndpoint(int id) => '$baseUrl/persons/$id';
}
