import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/person.dart';

/// Sunucu ve ağ hatalarını kullanıcıya anlaşılır Türkçe mesajlarla iletmek için özel hata sınıfı.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

/// Django REST Framework sunucusu ile tüm HTTP CRUD iletişimini yürüten servis sınıfı.
class PersonApiService {
  final http.Client _client;

  PersonApiService({http.Client? client}) : _client = client ?? http.Client();

  static const Duration _timeout = Duration(seconds: 10);

  static const Map<String, String> _jsonHeaders = {
    'Content-Type': 'application/json; charset=UTF-8',
    'Accept': 'application/json',
  };

  /// 1. LİSTELEME: GET /api/persons
  /// Sunucudaki tüm kişi kayıtlarını çekip `List<Person>` olarak döner.
  Future<List<Person>> getPersons() async {
    final uri = Uri.parse(ApiConfig.personsEndpoint);

    try {
      final response = await _client.get(uri, headers: _jsonHeaders).timeout(_timeout);

      if (response.statusCode == 200) {
        final decodedBody = utf8.decode(response.bodyBytes);
        final List<dynamic> jsonList = jsonDecode(decodedBody) as List<dynamic>;
        return jsonList
            .map((item) => Person.fromJson(item as Map<String, dynamic>))
            .toList();
      }

      throw ApiException(
        _extractErrorMessage(response, 'Kişi listesi alınamadı.'),
        statusCode: response.statusCode,
      );
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
        'Sunucu yanıt vermedi (zaman aşımı). Backend servisinin çalıştığından emin olun.',
      );
    } catch (_) {
      throw ApiException(
        'Sunucuya bağlanılamadı (${ApiConfig.baseUrl}). '
        'İnternet/yerel ağ bağlantınızı ve Django sunucusunu kontrol edin.',
      );
    }
  }

  /// 2. DETAY GETİRME: GET /api/persons/{id}
  /// Seçilen kişinin güncel bilgilerini benzersiz ID üzerinden sunucudan çeker.
  Future<Person> getPersonById(int id) async {
    final uri = Uri.parse(ApiConfig.personDetailEndpoint(id));

    try {
      final response = await _client.get(uri, headers: _jsonHeaders).timeout(_timeout);

      if (response.statusCode == 200) {
        final decodedBody = utf8.decode(response.bodyBytes);
        final Map<String, dynamic> jsonMap = jsonDecode(decodedBody) as Map<String, dynamic>;
        return Person.fromJson(jsonMap);
      }

      if (response.statusCode == 404) {
        throw const ApiException('Aranan kişi kaydı sunucuda bulunamadı.', statusCode: 404);
      }

      throw ApiException(
        _extractErrorMessage(response, 'Kişi detayları yüklenemedi.'),
        statusCode: response.statusCode,
      );
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException('Sunucu yanıt süresi aşıldı.');
    } catch (_) {
      throw const ApiException(
        'Kişi detayları alınırken sunucu bağlantısı kurulamadı.',
      );
    }
  }

  /// 3. EKLEME: POST /api/persons
  /// Formdan alınan yeni kişiyi JSON formatında sunucuya gönderir.
  Future<Person> createPerson(Person person) async {
    final uri = Uri.parse(ApiConfig.personsEndpoint);

    try {
      final response = await _client
          .post(
            uri,
            headers: _jsonHeaders,
            body: jsonEncode(person.toJson()),
          )
          .timeout(_timeout);

      if (response.statusCode == 201 || response.statusCode == 200) {
        final decodedBody = utf8.decode(response.bodyBytes);
        final Map<String, dynamic> jsonMap = jsonDecode(decodedBody) as Map<String, dynamic>;
        return Person.fromJson(jsonMap);
      }

      throw ApiException(
        _extractErrorMessage(response, 'Yeni kişi kaydı oluşturulamadı.'),
        statusCode: response.statusCode,
      );
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException('Kayıt sırasında sunucu zaman aşımına uğradı.');
    } catch (_) {
      throw const ApiException(
        'Kayıt gönderilemedi. Backend sunucusunun açık olduğundan emin olun.',
      );
    }
  }

  /// 4. GÜNCELLEME: PUT /api/persons/{id}
  /// Mevcut kişinin güncellenmiş form verilerini sunucuya iletir.
  Future<Person> updatePerson(int id, Person person) async {
    final uri = Uri.parse(ApiConfig.personDetailEndpoint(id));

    try {
      final response = await _client
          .put(
            uri,
            headers: _jsonHeaders,
            body: jsonEncode(person.toJson()),
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final decodedBody = utf8.decode(response.bodyBytes);
        final Map<String, dynamic> jsonMap = jsonDecode(decodedBody) as Map<String, dynamic>;
        return Person.fromJson(jsonMap);
      }

      throw ApiException(
        _extractErrorMessage(response, 'Kişi bilgileri güncellenemedi.'),
        statusCode: response.statusCode,
      );
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException('Güncelleme sırasında sunucu zaman aşımına uğradı.');
    } catch (_) {
      throw const ApiException(
        'Güncelleme isteği sunucuya iletilemedi. Bağlantınızı kontrol edin.',
      );
    }
  }

  /// 5. SİLME: DELETE /api/persons/{id}
  /// Belirtilen ID'li kaydı veritabanından kalıcı olarak siler.
  Future<void> deletePerson(int id) async {
    final uri = Uri.parse(ApiConfig.personDetailEndpoint(id));

    try {
      final response = await _client.delete(uri, headers: _jsonHeaders).timeout(_timeout);

      if (response.statusCode == 204 || response.statusCode == 200) {
        return;
      }

      throw ApiException(
        _extractErrorMessage(response, 'Kişi kaydı silinemedi.'),
        statusCode: response.statusCode,
      );
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException('Silme işlemi zaman aşımına uğradı.');
    } catch (_) {
      throw const ApiException(
        'Silme isteği gönderilemedi. Sunucu bağlantısını kontrol edin.',
      );
    }
  }

  /// Backend'den dönen doğrulama (400) veya detay (404/500) JSON mesajlarını okunaklı metne çevirir.
  String _extractErrorMessage(http.Response response, String fallbackMessage) {
    try {
      final decoded = utf8.decode(response.bodyBytes);
      if (decoded.trim().isEmpty) {
        return '$fallbackMessage (HTTP ${response.statusCode})';
      }

      final dynamic data = jsonDecode(decoded);
      if (data is Map<String, dynamic>) {
        if (data.containsKey('detail')) {
          return data['detail'].toString();
        }
        final messages = <String>[];
        for (final entry in data.entries) {
          final val = entry.value;
          if (val is List && val.isNotEmpty) {
            messages.add(val.first.toString());
          } else if (val != null) {
            messages.add(val.toString());
          }
        }
        if (messages.isNotEmpty) {
          return messages.join('\n');
        }
      }
    } catch (_) {
      // JSON ayrıştırılamazsa varsayılan mesaja düş
    }
    return '$fallbackMessage (HTTP ${response.statusCode})';
  }
}
