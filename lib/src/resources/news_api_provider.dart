import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' show Client;
import '../models/item_model.dart';
import '../models/user_model.dart';
import 'repository.dart';

final _root = 'https://hacker-news.firebaseio.com/v0';

// Sans timeout, un réseau lent bloque indéfiniment et le fallback
// hors-ligne du Repository ne se déclenche jamais.
const _timeout = Duration(seconds: 10);

class NewsApiProvider implements Source {
  Client client = Client();

  Future<dynamic> _getJson(String path) async {
    final response =
        await client.get(Uri.parse('$_root/$path')).timeout(_timeout);
    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode} sur $path');
    }
    return json.decode(utf8.decode(response.bodyBytes));
  }

  Future<List<int>> _fetchIds(String feed) async {
    final ids = await _getJson('$feed.json') as List<dynamic>;
    return ids.cast<int>();
  }

  @override
  Future<List<int>> fetchTopIds() => _fetchIds('topstories');
  @override
  Future<List<int>> fetchNewIds() => _fetchIds('newstories');
  @override
  Future<List<int>> fetchBestIds() => _fetchIds('beststories');
  @override
  Future<List<int>> fetchAskIds() => _fetchIds('askstories');
  @override
  Future<List<int>> fetchShowIds() => _fetchIds('showstories');
  @override
  Future<List<int>> fetchJobIds() => _fetchIds('jobstories');

  @override
  Future<ItemModel?> fetchItem(int id) async {
    final parsedJson = await _getJson('item/$id.json');
    if (parsedJson == null) return null;
    return ItemModel.fromJson(parsedJson);
  }

  static Future<UserModel?> getUser(String username) async {
    final client = Client();
    try {
      final response = await client
          .get(Uri.parse('$_root/user/$username.json'))
          .timeout(_timeout);
      if (response.statusCode != 200) return null;
      final body = utf8.decode(response.bodyBytes);
      if (body.isEmpty || body == 'null') return null;
      return UserModel.fromJson(json.decode(body));
    } catch (e) {
      return null;
    } finally {
      client.close();
    }
  }
}
