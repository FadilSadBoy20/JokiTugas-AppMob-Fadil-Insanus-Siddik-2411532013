import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tugasin_2013/models/service_model.dart';
import 'package:tugasin_2013/services/api_service.dart';

void main() {
  group('ApiService', () {
    test('mengembalikan daftar JSON bila status 200', () async {
      final service = ApiService(
        client: MockClient((request) async {
          return http.Response(
            jsonEncode([
              {'serviceId': 'srv_001', 'title': 'Jasa Flutter'},
            ]),
            200,
          );
        }),
      );

      final result = await service.getJsonList(
        Uri.parse('https://contoh.test/data'),
      );
      expect(result, hasLength(1));
      expect(result.first['title'], 'Jasa Flutter');
    });

    test('melempar ApiException bila status bukan 2xx', () async {
      final service = ApiService(
        client: MockClient((request) async => http.Response('404', 404)),
      );

      expect(
        () => service.getJsonList(Uri.parse('https://contoh.test/data')),
        throwsA(isA<ApiException>()),
      );
    });
  });

  test('Service.fromJson membaca angka dan memberi nilai bawaan', () {
    final service = Service.fromJson({
      'serviceId': 'srv_001',
      'title': 'Jasa Flutter',
      'price': 50000,
      'ratingAverage': 5, // JSON dapat mengirim 5, bukan 5.0.
    });

    expect(service.price, 50000);
    expect(service.ratingAverage, 5.0);
    expect(service.description, '');
    expect(service.isActive, isFalse);
  });
}
