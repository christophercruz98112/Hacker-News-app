import 'package:rxdart/rxdart.dart';
import '../models/item_model.dart';
import '../resources/repository.dart';

class CommentsBloc {
  final _repository = Repository();
  final _commentsFetcher = PublishSubject<int>();
  final _commentsOutput = BehaviorSubject<Map<int, Future<ItemModel?>>>();
  bool _disposed = false;

  // Stream
  Stream<Map<int, Future<ItemModel?>>> get itemWithComments =>
      _commentsOutput.stream;

  CommentsBloc() {
    _commentsFetcher.stream
        .transform(_commentsTransformer())
        .pipe(_commentsOutput);
  }

  // Charge uniquement l'item demandé. Les réponses (kids) sont demandées
  // par les widgets Comment au moment où elles deviennent visibles :
  // un thread de 1500 commentaires ne déclenche plus 1500 requêtes
  // à l'ouverture du détail.
  void fetchItemWithComments(int id) {
    if (_disposed) return;
    _commentsFetcher.sink.add(id);
  }

  ScanStreamTransformer<int, Map<int, Future<ItemModel?>>>
      _commentsTransformer() {
    return ScanStreamTransformer(
      (Map<int, Future<ItemModel?>> cache, int id, int index) {
        if (cache.containsKey(id)) return cache;
        // Copie : les StreamBuilder comparent les émissions par référence,
        // muter la map en place masquait des mises à jour.
        final next = Map<int, Future<ItemModel?>>.from(cache);
        next[id] = _repository.fetchItem(id);
        return next;
      },
      <int, Future<ItemModel?>>{},
    );
  }

  void dispose() {
    _disposed = true;
    _commentsFetcher.close();
    _commentsOutput.close();
  }
}
