import 'dart:convert';
import 'package:http/http.dart' show Client;
import '../models/item_model.dart';
import '../models/user_model.dart';
import 'repository.dart';

final _root = 'https://hacker-news.firebaseio.com/v0';

class NewsApiProvider implements Source {
  Client client = Client();

  @override
  Future<List<int>> fetchTopIds() async {
    final response = await client.get(Uri.parse('$_root/topstories.json'));
    final ids = json.decode(response.body);
    return ids.cast<int>();
  }

  @override
  Future<List<int>> fetchNewIds() async {
    final response = await client.get(Uri.parse('$_root/newstories.json'));
    final ids = json.decode(response.body);
    return ids.cast<int>();
  }

  @override
  Future<List<int>> fetchBestIds() async {
    final response = await client.get(Uri.parse('$_root/beststories.json'));
    final ids = json.decode(response.body);
    return ids.cast<int>();
  }

  @override
  Future<List<int>> fetchAskIds() async {
    final response = await client.get(Uri.parse('$_root/askstories.json'));
    final ids = json.decode(response.body);
    return ids.cast<int>();
  }

  @override
  Future<List<int>> fetchShowIds() async {
    final response = await client.get(Uri.parse('$_root/showstories.json'));
    final ids = json.decode(response.body);
    return ids.cast<int>();
  }

  @override
  Future<List<int>> fetchJobIds() async {
    final response = await client.get(Uri.parse('$_root/jobstories.json'));
    final ids = json.decode(response.body);
    return ids.cast<int>();
  }

  @override
  Future<ItemModel?> fetchItem(int id) async {
    final response = await client.get(Uri.parse('$_root/item/$id.json'));
    final decoded = utf8.decode(response.bodyBytes);
    final parsedJson = json.decode(decoded);
    if (parsedJson == null) return null;
    return ItemModel.fromJson(parsedJson);
  }

  Future<UserModel?> fetchUser(String username) async {
    final response = await client.get(Uri.parse('$_root/user/$username.json'));
    if (response.body == 'null') return null;
    final parsedJson = json.decode(response.body);
    return UserModel.fromJson(parsedJson);
  }

  static Future<UserModel?> getUser(String username) async {
    final client = Client();
    try {
      final response = await client.get(Uri.parse('$_root/user/$username.json')).timeout(
        const Duration(seconds: 10),
      );
      if (response.body == 'null' || response.body.isEmpty) return null;
      final parsedJson = json.decode(response.body);
      return UserModel.fromJson(parsedJson);
    } catch (e) {
      return null;
    }
  }
}
