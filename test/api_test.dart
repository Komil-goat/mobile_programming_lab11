import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lab11/data/product_api.dart';

void main() {
  test('getProducts returns one product when MockClient returns fixture in a page', () async {
    final rawFixture = File('test/fixtures/product.json').readAsStringSync();
    final productMap = jsonDecode(rawFixture) as Map<String, dynamic>;
    final pageBody = jsonEncode({
      'products': [productMap],
      'total': 1,
      'skip': 0,
      'limit': 20,
    });

    final client = MockClient((_) async => http.Response(pageBody, 200));
    final api = ProductApi(client: client);

    final page = await api.getProducts();
    expect(page.products, hasLength(1));
    expect(page.products.first.title, 'Essence Mascara Lash Princess');
  });

  test('getProduct throws ApiException when MockClient returns 404', () async {
    final client = MockClient((_) async => http.Response('Not Found', 404));
    final api = ProductApi(client: client);

    expect(() => api.getProduct(0), throwsA(isA<ApiException>()));
  });
}
