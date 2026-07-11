import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' show Client;

class SearchResult {
  final int id;
  final String title;
  final String? url;
  final int points;
  final int numComments;
  final String author;
  final int createdAt;

  SearchResult({
    required this.id,
    required this.title,
    this.url,
    required this.points,
    required this.numComments,
    required this.author,
    required this.createdAt,
  });

  factory SearchResult.fromJson(Map<String, dynamic> json) {
    return SearchResult(
      id: int.tryParse(json['objectID'] as String? ?? '0') ?? 0,
      title: json['title'] as String? ?? '',
      url: json['url'] as String?,
      points: json['points'] as int? ?? 0,
      numComments: json['num_comments'] as int? ?? 0,
      author: json['author'] as String? ?? '',
      createdAt: json['created_at_i'] as int? ?? 0,
    );
  }
}

class SearchApiProvider {
  final Client _client = Client();
  static const _base = 'https://hn.algolia.com/api/v1';

  Future<List<SearchResult>> search(String query) async {
    if (query.trim().isEmpty) return [];
    final uri = Uri.parse(
      '$_base/search?query=${Uri.encodeQueryComponent(query)}&tags=story&hitsPerPage=30',
    );
    final response = await _client.get(uri).timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode} sur la recherche Algolia');
    }
    final decoded =
        json.decode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    final hits = decoded['hits'] as List<dynamic>? ?? [];
    return hits
        .map((h) => SearchResult.fromJson(h as Map<String, dynamic>))
        .where((r) => r.id != 0 && r.title.isNotEmpty)
        .toList();
  }
}
