import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lab11/models/product.dart';

void main() {
  test('parses Product from test/fixtures/product.json', () {
    final raw = File('test/fixtures/product.json').readAsStringSync();
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final product = Product.fromJson(json);

    expect(product.title, 'Essence Mascara Lash Princess');
    expect(product.price, isA<double>());
    expect(product.tags, hasLength(2));
    expect(product.reviews, hasLength(3));
  });

  test('handles missing brand and tags in hand-written map', () {
    final json = <String, dynamic>{
      'id': 42,
      'title': 'Sample Product',
      'price': 15,
      'rating': 4.5,
      'thumbnail': 'https://example.com/thumb.png',
      'dimensions': {'width': 10, 'height': 20, 'depth': 5},
      'reviews': <Map<String, dynamic>>[],
    };

    final product = Product.fromJson(json);
    expect(product.brand, isNull);
    expect(product.tags, isEmpty);
  });
}

