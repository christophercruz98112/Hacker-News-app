import 'dart:async';
import 'package:rxdart/rxdart.dart';
import '../models/item_model.dart';
import '../resources/repository.dart';

class CommentsBloc{
  final _repository = Repository();
  final _commentsFetcher = PublishSubject<int>();
  final _commentsOutput = BehaviorSubject<Map<int,Future<ItemModel?>>>();

  // Stream
  Stream<Map<int,Future<ItemModel?>>> get itemWithComments => _commentsOutput.stream;

  // Sink
  Function(int) get fetchItemWithComments => _commentsFetcher.sink.add;

  CommentsBloc() {
    _commentsFetcher.stream.transform(_commentsTransformer()).pipe(
        _commentsOutput);
  }

  _commentsTransformer(){
    return ScanStreamTransformer<int, Map<int, Future<ItemModel?>>>(
  (cache, int id, index){
      cache[id] = _repository.fetchItem(id);
      cache[id]!.then((ItemModel? item){
        final kids = item?.kids;
        if (kids != null){
          for (var kidId in kids){
            fetchItemWithComments(kidId);
          }
        }
      });
      return cache;
    },
    <int, Future<ItemModel?>>{},
    );
  }

  void dispose(){
    _commentsFetcher.close();
    _commentsOutput.close();
  }
}