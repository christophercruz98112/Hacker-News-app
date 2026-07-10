import 'dart:convert';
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

  Future<void> init() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, "hacker_items.db");
    db = await openDatabase(
      path,
      version: 3,
      onCreate: (Database newDb, int version) async {
        await newDb.execute("""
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
        await newDb.execute("""
          CREATE TABLE favorites (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            item_id INTEGER UNIQUE NOT NULL
          )
        """);
        await newDb.execute("""
          CREATE TABLE feed_cache (
            feed TEXT PRIMARY KEY,
            ids TEXT NOT NULL,
            cached_at INTEGER NOT NULL
          )
        """);
      },
      onUpgrade: (Database db, int oldVersion, int newVersion) async {
        if (oldVersion < 2) {
          await db.execute("""
            CREATE TABLE IF NOT EXISTS favorites (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              item_id INTEGER UNIQUE NOT NULL
            )
          """);
        }
        if (oldVersion < 3) {
          await db.execute("""
            CREATE TABLE IF NOT EXISTS feed_cache (
              feed TEXT PRIMARY KEY,
              ids TEXT NOT NULL,
              cached_at INTEGER NOT NULL
            )
          """);
        }
      },
    );
  }

  // ── Items ────────────────────────────────────────────────────────────────

  @override
  Future<ItemModel?> fetchItem(int id) async {
    if (db == null) await init();
    final maps = await db!.query(
      "hacker_Items",
      columns: null,
      where: "id = ?",
      whereArgs: [id],
    );
    if (maps.isNotEmpty) return ItemModel.fromDb(maps.first);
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
    await db!.delete("feed_cache");
    return db!.delete("hacker_Items");
  }

  // Invalide seulement les items (scores, compteurs...) en gardant les
  // listes d'ids : le fallback hors-ligne reste intact.
  Future<int> clearItems() async {
    if (db == null) await init();
    return db!.delete("hacker_Items");
  }

  // ── Feed ID cache ────────────────────────────────────────────────────────

  Future<List<int>> fetchFeedIds(String feed) async {
    if (db == null) await init();
    final maps = await db!.query(
      "feed_cache",
      columns: ['ids'],
      where: "feed = ?",
      whereArgs: [feed],
    );
    if (maps.isEmpty) return [];
    return List<int>.from(jsonDecode(maps.first['ids'] as String));
  }

  Future<void> saveFeedIds(String feed, List<int> ids) async {
    if (db == null) await init();
    await db!.insert(
      "feed_cache",
      {
        'feed': feed,
        'ids': jsonEncode(ids),
        'cached_at': DateTime.now().millisecondsSinceEpoch ~/ 1000,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<List<int>> fetchTopIds()  => fetchFeedIds('top');
  @override
  Future<List<int>> fetchNewIds()  => fetchFeedIds('new');
  @override
  Future<List<int>> fetchBestIds() => fetchFeedIds('best');
  @override
  Future<List<int>> fetchAskIds()  => fetchFeedIds('ask');
  @override
  Future<List<int>> fetchShowIds() => fetchFeedIds('show');
  @override
  Future<List<int>> fetchJobIds()  => fetchFeedIds('job');

  // ── Favorites ────────────────────────────────────────────────────────────

  Future<Set<int>> getFavoriteIds() async {
    if (db == null) await init();
    final rows = await db!.query("favorites", columns: ["item_id"]);
    return rows.map((r) => r["item_id"] as int).toSet();
  }

  Future<void> addFavorite(int itemId) async {
    if (db == null) await init();
    await db!.insert(
      "favorites",
      {"item_id": itemId},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> removeFavorite(int itemId) async {
    if (db == null) await init();
    await db!.delete("favorites", where: "item_id = ?", whereArgs: [itemId]);
  }
}

final newsDbProvider = NewsDbProvider();
