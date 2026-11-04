import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:itsm_mobile/main.dart';
import 'package:itsm_mobile/models/person.dart';
import 'package:itsm_mobile/services/person_api_service.dart';
import 'package:itsm_mobile/utils/validators.dart';

http.Response _utf8JsonResponse(Object body, int statusCode) {
  final bytes = Uint8List.fromList(utf8.encode(jsonEncode(body)));
  return http.Response.bytes(
    bytes,
    statusCode,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}

void main() {
  final sampleJsonList = [
    {
      'id': 1,
      'fullName': 'Çetin Öztürkmen',
      'department': 'Dijital Dönüşüm Ofisi',
      'photoUrl': '',
      'birthPlace': 'Eskişehir',
      'birthDate': '1991-03-18',
      'email': 'cetin.ozturkmen@itsm-kurumsal.local',
      'phone': '+90 532 418 27 14',
    },
    {
      'id': 2,
      'fullName': 'Zeynep Korkmazer',
      'department': 'Bilgi Güvenliği ve Uyum',
      'photoUrl': '',
      'birthPlace': 'İzmir',
      'birthDate': '1995-08-24',
      'email': 'zeynep.korkmazer@itsm-kurumsal.local',
      'phone': '+90 535 609 83 41',
    },
  ];

  test('Person fromJson, toJson ve baş harf üretimi doğru çalışır', () {
    final person = Person.fromJson(sampleJsonList.first);
    expect(person.id, 1);
    expect(person.fullName, 'Çetin Öztürkmen');
    expect(person.initials, 'ÇÖ');

    final serialized = person.toJson();
    expect(serialized['fullName'], 'Çetin Öztürkmen');
    expect(serialized['birthDate'], '1991-03-18');
    expect(serialized.containsKey('id'), isFalse);
  });

  test('PersonValidators geçerli ve hatalı girdileri doğru ayırır', () {
    expect(PersonValidators.validateFullName('K'), isNotNull);
    expect(PersonValidators.validateFullName('Mert Yalçıner'), isNull);

    expect(PersonValidators.validateEmail('hatali-mail'), isNotNull);
    expect(PersonValidators.validateEmail('koray@itsm.local'), isNull);

    expect(PersonValidators.validatePhone('12345'), isNotNull);
    expect(PersonValidators.validatePhone('+90 532 418 27 14'), isNull);

    expect(PersonValidators.validateBirthDate('2099-01-01'), isNotNull);
    expect(PersonValidators.validateBirthDate('1994-04-12'), isNull);
  });

  testWidgets('Kişi Merkezi, Arama, Genel Bakış ve Profil Kartı akışı çalışır',
      (WidgetTester tester) async {
    final mockClient = MockClient((request) async {
      if (request.method == 'GET' && request.url.path.endsWith('/persons')) {
        return _utf8JsonResponse(sampleJsonList, 200);
      }
      if (request.method == 'GET' && request.url.path.endsWith('/persons/1')) {
        return _utf8JsonResponse(sampleJsonList.first, 200);
      }
      if (request.method == 'DELETE' && request.url.path.endsWith('/persons/1')) {
        return http.Response('', 204);
      }
      return _utf8JsonResponse({'detail': 'Bulunamadı'}, 404);
    });

    final apiService = PersonApiService(client: mockClient);

    await tester.pumpWidget(ItsmApp(apiService: apiService));
    await tester.pumpAndSettle();

    // 1. Kişi Merkezi ve toplam kişi sayısı kontrolü
    expect(find.text('Kurumsal Kişi Merkezi'), findsOneWidget);
    expect(find.text('Toplam: 2'), findsOneWidget);
    expect(find.text('Çetin Öztürkmen'), findsOneWidget);
    expect(find.text('Zeynep Korkmazer'), findsOneWidget);

    // 2. Arama filtresi kontrolü
    await tester.enterText(find.byType(TextField), 'Zeynep');
    await tester.pumpAndSettle();
    expect(find.text('Zeynep Korkmazer'), findsOneWidget);
    expect(find.text('Çetin Öztürkmen'), findsNothing);

    // Aramayı temizle
    await tester.tap(find.byTooltip('Aramayı Temizle'));
    await tester.pumpAndSettle();
    expect(find.text('Çetin Öztürkmen'), findsOneWidget);

    // 3. Genel Bakış sekmesi istatistik kontrolü
    await tester.tap(find.text('Genel Bakış'));
    await tester.pumpAndSettle();
    expect(find.text('Kurumsal Organizasyon Özeti'), findsOneWidget);
    expect(find.text('DEPARTMAN DAĞILIMI'), findsOneWidget);

    // 4. Tekrar Kişi Merkezi'ne dönüp Profil Kartı ve Silme Onayı diyaloğunu kontrol et
    await tester.tap(find.text('Kişi Merkezi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Çetin Öztürkmen'));
    await tester.pumpAndSettle();

    expect(find.text('Profil Kartı'), findsOneWidget);
    expect(find.text('Eskişehir'), findsOneWidget);
    expect(find.text('Düzenle'), findsOneWidget);
    expect(find.text('Kişiyi Sil'), findsOneWidget);

    await tester.tap(find.text('Kişiyi Sil'));
    await tester.pumpAndSettle();
    expect(find.text('Kişi Kaydını Sil'), findsOneWidget);
    expect(find.text('Vazgeç'), findsOneWidget);
  });
}
