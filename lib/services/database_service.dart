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
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE favorites (
        userId TEXT NOT NULL,
        id INTEGER NOT NULL,
        title TEXT NOT NULL,
        artist TEXT NOT NULL,
        date TEXT NOT NULL,
        medium TEXT NOT NULL,
        imageId TEXT NOT NULL,
        description TEXT NOT NULL,
        placeOfOrigin TEXT,
        PRIMARY KEY (userId, id)
      )
    ''');
  }

  Future<void> _upgradeDB(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await db.execute(
        'ALTER TABLE favorites RENAME TO favorites_old',
      );

      await _createDB(db, newVersion);

      await db.execute('''
        INSERT INTO favorites (
          userId, id, title, artist, date, medium,
          imageId, description, placeOfOrigin
        )
        SELECT
          '', id, title, artist, date, medium,
          imageId, description, placeOfOrigin
        FROM favorites_old
      ''');

      await db.execute('DROP TABLE favorites_old');
    }
  }

  Future<void> insertFavorite(
    Artwork artwork,
    String userId,
  ) async {
    final db = await instance.database;

    await db.insert(
      'favorites',
      {
        'userId': userId,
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

  Future<List<Artwork>> getFavorites(String userId) async {
    final db = await instance.database;

    final result = await db.query(
      'favorites',
      where: 'userId = ?',
      whereArgs: [userId],
    );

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

  Future<void> deleteFavorite(
    int id,
    String userId,
  ) async {
    final db = await instance.database;

    await db.delete(
      'favorites',
      where: 'id = ? AND userId = ?',
      whereArgs: [id, userId],
    );
  }
}