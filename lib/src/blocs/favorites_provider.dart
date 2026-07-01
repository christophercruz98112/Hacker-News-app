import 'package:flutter/material.dart';
import '../resources/news_db_provider.dart';

class FavoritesProvider extends ChangeNotifier {
  Set<int> _ids = {};

  Set<int> get ids => _ids;

  bool isFavorite(int id) => _ids.contains(id);

  Future<void> load() async {
    _ids = await newsDbProvider.getFavoriteIds();
    notifyListeners();
  }

  Future<void> toggle(int id) async {
    if (_ids.contains(id)) {
      await newsDbProvider.removeFavorite(id);
      _ids.remove(id);
    } else {
      await newsDbProvider.addFavorite(id);
      _ids.add(id);
    }
    notifyListeners();
  }
}
