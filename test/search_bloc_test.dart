import 'dart:convert';
import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lab11/bloc/search_bloc.dart';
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

  blocTest<SearchBloc, SearchState>(
    "SearchSubmitted('phone') gives loading then results",
    build: () {
      final client = MockClient((_) async => http.Response(pageBody, 200));
      return SearchBloc(ProductApi(client: client));
    },
    act: (bloc) => bloc.add(const SearchSubmitted('phone')),
    expect: () => [isA<SearchLoading>(), isA<SearchResults>()],
  );

  blocTest<SearchBloc, SearchState>(
    "SearchSubmitted('   ') gives only SearchIdle",
    build: () {
      final client = MockClient((_) async => http.Response(pageBody, 200));
      return SearchBloc(ProductApi(client: client));
    },
    act: (bloc) => bloc.add(const SearchSubmitted('   ')),
    expect: () => [isA<SearchIdle>()],
  );
}
