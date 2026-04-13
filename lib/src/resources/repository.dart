import 'dart:async';
import 'news_api_provider.dart';
import 'news_db_provider.dart';
import '../models/item_model.dart';
import '../models/user_model.dart';

class Repository {
  List<Source> sources = <Source>[newsDbProvider, NewsApiProvider()];

  List<Cache> caches = <Cache>[newsDbProvider];

  // Récupération des Top Stories
  Future<List<int>> fetchTopIds() {
    return sources[1].fetchTopIds();
  }

  // Nouvelles méthodes pour les autres catégories
  Future<List<int>> fetchNewIds() {
    return sources[1].fetchNewIds();
  }

  Future<List<int>> fetchBestIds() {
    return sources[1].fetchBestIds();
  }

  Future<List<int>> fetchAskIds() {
    return sources[1].fetchAskIds();
  }

  Future<List<int>> fetchShowIds() {
    return sources[1].fetchShowIds();
  }

  Future<List<int>> fetchJobIds() {
    return sources[1].fetchJobIds();
  }

  Future<UserModel?> fetchUser(String username) async {
    return (sources[1] as NewsApiProvider).fetchUser(username);
  }

  final Map<int, Future<ItemModel?>> _itemsFetching = {};

  Future<ItemModel?> fetchItem(int id) async {
    if (_itemsFetching.containsKey(id)) {
      return _itemsFetching[id];
    }

    final future = () async {
      Source? source;
      ItemModel? item;

      for (source in sources) {
        item = await source.fetchItem(id);
        if (item != null) {
          //print('item trouve $id dans source');

          for (var cache in caches) {
            cache.addItem(item);
          }
          break;
        } else {
          //print('item $id pas trouver dans source');
        }
      }
      if (item == null) {
        print('item $id pas trouver dans aucune source');
      }
      return item;
    }();

    _itemsFetching[id] = future;
    return future;
  }

  Future<void> clearCache() async {
    _itemsFetching.clear();
    for (var cache in caches) {
      await cache.clear();
    }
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
