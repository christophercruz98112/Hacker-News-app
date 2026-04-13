import 'package:hacker/src/resources/news_api_provider.dart';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:http/testing.dart';

void main() {
  test('FetchTopIds returns a list of  ids', () async {
    final newsApi = NewsApiProvider();
    newsApi.client = MockClient((request) async {
      return Response(json.encode([1, 2, 3, 4]), 200);
    });

    final ids = await newsApi.fetchTopIds();

    expect(ids, [1, 2, 3, 4]);
  });

  test('FetchItem return a specific item', () async {
    final newApi = NewsApiProvider();
    newApi.client = MockClient((request) async {
      final jsonMap = {'id': 2};
      return Response(json.encode(jsonMap), 200);
    });

    final item = await newApi.fetchItem(20);

    expect(item, isNotNull);
    expect(item!.id, 2);
  });
}
