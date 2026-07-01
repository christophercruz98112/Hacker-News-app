import 'dart:async';
import 'news_api_provider.dart';
import 'news_db_provider.dart';
import '../models/item_model.dart';
import '../models/user_model.dart';

class Repository {
  final _api = NewsApiProvider();

  // Essaie l'API, sauvegarde en DB, puis retombe sur la DB si hors-ligne.
  Future<List<int>> fetchTopIds()  => _fetchIds('top',  () => _api.fetchTopIds());
  Future<List<int>> fetchNewIds()  => _fetchIds('new',  () => _api.fetchNewIds());
  Future<List<int>> fetchBestIds() => _fetchIds('best', () => _api.fetchBestIds());
  Future<List<int>> fetchAskIds()  => _fetchIds('ask',  () => _api.fetchAskIds());
  Future<List<int>> fetchShowIds() => _fetchIds('show', () => _api.fetchShowIds());
  Future<List<int>> fetchJobIds()  => _fetchIds('job',  () => _api.fetchJobIds());

  Future<List<int>> _fetchIds(
      String feed, Future<List<int>> Function() fromApi) async {
    try {
      final ids = await fromApi();
      // Sauvegarde en cache DB pour le mode hors-ligne
      await newsDbProvider.saveFeedIds(feed, ids);
      return ids;
    } catch (_) {
      // Réseau indisponible → retourne le cache local
      final cached = await newsDbProvider.fetchFeedIds(feed);
      return cached;
    }
  }

  Future<UserModel?> fetchUser(String username) async {
    try {
      return await _api.fetchUser(username);
    } catch (_) {
      return null;
    }
  }

  final Map<int, Future<ItemModel?>> _itemsFetching = {};

  Future<ItemModel?> fetchItem(int id) async {
    if (_itemsFetching.containsKey(id)) return _itemsFetching[id];

    final future = _doFetchItem(id);
    _itemsFetching[id] = future;
    return future;
  }

  Future<ItemModel?> _doFetchItem(int id) async {
    // 1. Essaie la DB (cache)
    try {
      final cached = await newsDbProvider.fetchItem(id);
      if (cached != null) return cached;
    } catch (_) {}

    // 2. Essaie l'API
    try {
      final item = await _api.fetchItem(id);
      if (item != null) {
        await newsDbProvider.addItem(item);
      }
      return item;
    } catch (_) {
      return null;
    }
  }

  Future<void> clearCache() async {
    _itemsFetching.clear();
    await newsDbProvider.clear();
  }
}

abstract class Source {
  Future<List<int>> fetchTopIds();
  Future<List<int>> fetchNewIds();
  Future<List<int>> fetchBestIds();
  Future<List<int>> fetchAskIds();
  Future<List<int>> fetchShowIds();
  Future<List<int>> fetchJobIds();
  Future<ItemModel?> fetchItem(int id);
}

abstract class Cache {
  Future<int> addItem(ItemModel item);
  Future<int> clear();
}
