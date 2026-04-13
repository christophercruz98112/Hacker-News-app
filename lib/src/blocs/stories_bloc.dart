import 'dart:async';
import 'package:rxdart/rxdart.dart';
import '../models/item_model.dart';
import '../resources/repository.dart';

class StoriesBloc {
  final _repository = Repository();
  final _topIds = BehaviorSubject<List<int>>();
  final _itemsOutput = BehaviorSubject<Map<int, Future<ItemModel?>>>();
  final _itemsFetcher = PublishSubject<int>();

  // Getter to Streams
  Stream<List<int>> get topIds => _topIds.stream;
  Stream<Map<int, Future<ItemModel?>>> get items => _itemsOutput.stream;

  // Getter to sink
  Function(int) get fetchItem => _itemsFetcher.sink.add;

  StoriesBloc() {
    fetchTopIds(); // Fetch initial data when BLoC is created
    _itemsFetcher.stream.transform(_itemsTransformer()).pipe(_itemsOutput);
  }

  Future<void> fetchTopIds() async {
    final ids = await _repository.fetchTopIds();
    _topIds.sink.add(ids);
  }

  // Nouvelles méthodes pour les autres catégories
  Future<void> fetchNewIds() async {
    final ids = await _repository.fetchNewIds();
    _topIds.sink.add(ids);
  }

  Future<void> fetchBestIds() async {
    final ids = await _repository.fetchBestIds();
    _topIds.sink.add(ids);
  }

  Future<void> fetchAskIds() async {
    final ids = await _repository.fetchAskIds();
    _topIds.sink.add(ids);
  }

  Future<void> fetchShowIds() async {
    final ids = await _repository.fetchShowIds();
    _topIds.sink.add(ids);
  }

  Future<void> fetchJobIds() async {
    final ids = await _repository.fetchJobIds();
    _topIds.sink.add(ids);
  }

  Future<void> clearCache() async {
    return _repository.clearCache();
  }

  Future<void> fetchTopStories() async {
    _topIds.sink.add([]);
    await _repository.clearCache();
  }

  _itemsTransformer() {
    return ScanStreamTransformer(
      (Map<int, Future<ItemModel?>> cache, int id, int index) {
        final newCache = Map<int, Future<ItemModel?>>.from(cache);
        newCache[id] = _repository.fetchItem(id);
        return newCache;
      },
      <int, Future<ItemModel?>>{},
    );
  }

  dispose() {
    _topIds.close();
    _itemsFetcher.close();
    _itemsOutput.close();
  }
}