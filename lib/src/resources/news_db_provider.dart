import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:path/path.dart';
import '../models/item_model.dart';
import 'repository.dart';

class NewsDbProvider implements Source, Cache {
  Database? db;

  NewsDbProvider() {
    init();
  }

  @override
  Future<List<int>> fetchTopIds() async => [];

  @override
  Future<List<int>> fetchNewIds() async => [];

  @override
  Future<List<int>> fetchBestIds() async => [];

  @override
  Future<List<int>> fetchAskIds() async => [];

  @override
  Future<List<int>> fetchShowIds() async => [];

  @override
  Future<List<int>> fetchJobIds() async => [];

  Future<void> init() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, "hacker_items.db");
    db = await openDatabase(
      path,
      version: 1,
      onCreate: (Database newDb, int version) {
        newDb.execute("""
          CREATE TABLE hacker_Items (
            id INTEGER PRIMARY KEY,
            type TEXT,
            deleted INTEGER,
            by TEXT,
            time INTEGER,
            text TEXT,
            parent INTEGER,
            poll INTEGER,
            kids BLOB,
            dead INTEGER,
            url TEXT,
            score INTEGER,
            title TEXT,
            parts BLOB,
            descendants INTEGER
          )
        """);
      },
    );
  }

  @override
  Future<ItemModel?> fetchItem(int id) async {
    if (db == null) await init();
    final maps = await db!.query(
      "hacker_Items",
      columns: null,
      where: "id = ?",
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return ItemModel.fromDb(maps.first);
    }
    return null;
  }

  @override
  Future<int> addItem(ItemModel item) async {
    if (db == null) await init();
    return await db!.insert(
      "hacker_Items",
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  @override
  Future<int> clear() async {
    if (db == null) return 0;
    return db!.delete("hacker_Items");
  }
}

final newsDbProvider = NewsDbProvider();
