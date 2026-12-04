import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/artwork.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();

  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('artory.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE favorites (
        id INTEGER PRIMARY KEY,
        title TEXT NOT NULL,
        artist TEXT NOT NULL,
        date TEXT NOT NULL,
        medium TEXT NOT NULL,
        imageId TEXT NOT NULL,
        description TEXT NOT NULL,
        placeOfOrigin TEXT
      )
    ''');
  }

  Future<void> insertFavorite(Artwork artwork) async {
    final db = await instance.database;

    await db.insert(
      'favorites',
      {
        'id': artwork.id,
        'title': artwork.title,
        'artist': artwork.artist,
        'date': artwork.date,
        'medium': artwork.medium,
        'imageId': artwork.imageId,
        'description': artwork.description,
        'placeOfOrigin': artwork.placeOfOrigin,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Artwork>> getFavorites() async {
    final db = await instance.database;

    final result = await db.query('favorites');

    return result.map((item) {
      return Artwork(
        id: item['id'] as int,
        title: item['title'] as String,
        artist: item['artist'] as String,
        date: item['date'] as String,
        medium: item['medium'] as String,
        imageId: item['imageId'] as String,
        description: item['description'] as String,
        placeOfOrigin: item['placeOfOrigin'] as String?,
      );
    }).toList();
  }

  Future<void> deleteFavorite(int id) async {
    final db = await instance.database;

    await db.delete(
      'favorites',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}