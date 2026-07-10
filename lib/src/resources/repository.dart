import 'dart:async';
import 'news_api_provider.dart';
import 'news_db_provider.dart';
import '../models/item_model.dart';
import '../models/user_model.dart';

class Repository {
  final _api = NewsApiProvider();

  // Essaie l'API, sauvegarde en DB, puis retombe sur la DB si hors-ligne.
  // refresh: true (pull-to-refresh) invalide les items mis en cache — mais
  // seulement APRÈS une réponse API réussie, pour ne jamais détruire le
  // cache hors-ligne quand le réseau est indisponible.
  Future<List<int>> fetchTopIds({bool refresh = false}) =>
      _fetchIds('top', () => _api.fetchTopIds(), refresh: refresh);
  Future<List<int>> fetchNewIds({bool refresh = false}) =>
      _fetchIds('new', () => _api.fetchNewIds(), refresh: refresh);
  Future<List<int>> fetchBestIds({bool refresh = false}) =>
      _fetchIds('best', () => _api.fetchBestIds(), refresh: refresh);
  Future<List<int>> fetchAskIds({bool refresh = false}) =>
      _fetchIds('ask', () => _api.fetchAskIds(), refresh: refresh);
  Future<List<int>> fetchShowIds({bool refresh = false}) =>
      _fetchIds('show', () => _api.fetchShowIds(), refresh: refresh);
  Future<List<int>> fetchJobIds({bool refresh = false}) =>
      _fetchIds('job', () => _api.fetchJobIds(), refresh: refresh);

  Future<List<int>> _fetchIds(
    String feed,
    Future<List<int>> Function() fromApi, {
    bool refresh = false,
  }) async {
    try {
      final ids = await fromApi();
      if (refresh) {
        // Le réseau répond : on peut invalider les items pour récupérer
        // scores et compteurs de commentaires à jour.
        _itemsFetching.clear();
        await newsDbProvider.clearItems();
      }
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

  Future<ItemModel?> fetchItem(int id) {
    final pending = _itemsFetching[id];
    if (pending != null) return pending;

    final future = _doFetchItem(id);
    _itemsFetching[id] = future;
    // Ne pas mémoriser les échecs : un item revenu null (hors-ligne au
    // moment du fetch) doit pouvoir être retenté plus tard.
    future.then((item) {
      if (item == null) _itemsFetching.remove(id);
    });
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
