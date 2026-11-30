import 'dart:convert';
import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lab11/cubit/products_cubit.dart';
import 'package:lab11/data/product_api.dart';

void main() {
  final rawFixture = File('test/fixtures/product.json').readAsStringSync();
  final productMap = jsonDecode(rawFixture) as Map<String, dynamic>;
  final pageBody = jsonEncode({
    'products': [productMap],
    'total': 1,
    'skip': 0,
    'limit': 20,
  });

  blocTest<ProductsCubit, ProductsState>(
    'load emits [ProductsLoading, ProductsLoaded] on success',
    build: () {
      final client = MockClient((_) async => http.Response(pageBody, 200));
      return ProductsCubit(ProductApi(client: client));
    },
    act: (cubit) => cubit.load(),
    expect: () => [isA<ProductsLoading>(), isA<ProductsLoaded>()],
  );

  blocTest<ProductsCubit, ProductsState>(
    'load emits [ProductsLoading, ProductsError] on failure',
    build: () {
      final client = MockClient((_) async => http.Response('Error', 500));
      return ProductsCubit(ProductApi(client: client));
    },
    act: (cubit) => cubit.load(),
    expect: () => [isA<ProductsLoading>(), isA<ProductsError>()],
  );
}
