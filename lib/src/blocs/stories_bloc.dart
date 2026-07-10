import 'dart:async';
import 'package:rxdart/rxdart.dart';
import '../models/item_model.dart';
import '../resources/repository.dart';

class StoriesBloc {
  final _repository = Repository();
  final _topIds = BehaviorSubject<List<int>>();
  final _itemsOutput = BehaviorSubject<Map<int, Future<ItemModel?>>>();
  final _itemsFetcher = PublishSubject<int>();
  bool _disposed = false;

  Stream<List<int>> get topIds => _topIds.stream;
  Stream<Map<int, Future<ItemModel?>>> get items => _itemsOutput.stream;
  Function(int) get fetchItem => _itemsFetcher.sink.add;

  StoriesBloc() {
    fetchTopIds();
    _itemsFetcher.stream.transform(_itemsTransformer()).pipe(_itemsOutput);
  }

  Future<void> fetchTopIds({bool refresh = false}) =>
      _emitIds(() => _repository.fetchTopIds(refresh: refresh));
  Future<void> fetchNewIds({bool refresh = false}) =>
      _emitIds(() => _repository.fetchNewIds(refresh: refresh));
  Future<void> fetchBestIds({bool refresh = false}) =>
      _emitIds(() => _repository.fetchBestIds(refresh: refresh));
  Future<void> fetchAskIds({bool refresh = false}) =>
      _emitIds(() => _repository.fetchAskIds(refresh: refresh));
  Future<void> fetchShowIds({bool refresh = false}) =>
      _emitIds(() => _repository.fetchShowIds(refresh: refresh));
  Future<void> fetchJobIds({bool refresh = false}) =>
      _emitIds(() => _repository.fetchJobIds(refresh: refresh));

  Future<void> _emitIds(Future<List<int>> Function() fetch) async {
    try {
      final ids = await fetch();
      if (_disposed) return;
      _topIds.sink.add(ids);
      unawaited(_prefetch(ids));
    } catch (_) {
      if (_disposed) return;
      _topIds.sink.add([]);
    }
  }

  // Prefetch first 40 items in background: 4 batches of 10 concurrent requests.
  // Items already in SQLite are returned instantly; missing ones are fetched
  // from the API and cached so they're available offline on next launch.
  Future<void> _prefetch(List<int> ids) async {
    const batchSize = 10;
    final toFetch = ids.take(40).toList();
    for (var i = 0; i < toFetch.length; i += batchSize) {
      if (_disposed) return;
      final batch = toFetch.skip(i).take(batchSize);
      await Future.wait(
        batch.map((id) => _repository.fetchItem(id).catchError((_) => null)),
      );
      await Future.delayed(const Duration(milliseconds: 150));
    }
  }

  ScanStreamTransformer<int, Map<int, Future<ItemModel?>>> _itemsTransformer() {
    return ScanStreamTransformer(
      (Map<int, Future<ItemModel?>> cache, int id, int index) {
        final newCache = Map<int, Future<ItemModel?>>.from(cache);
        newCache[id] = _repository.fetchItem(id);
        return newCache;
      },
      <int, Future<ItemModel?>>{},
    );
  }

  void dispose() {
    _disposed = true;
    _topIds.close();
    _itemsFetcher.close();
    _itemsOutput.close();
  }
}