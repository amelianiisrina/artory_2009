import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/artwork.dart';

class DatabaseService {
  // Singleton: hanya ada satu instance DatabaseService selama aplikasi berjalan.
  static final DatabaseService instance = DatabaseService._init();

  // Menyimpan koneksi database agar tidak perlu membuka database berulang kali.
  static Database? _database;

  // Constructor private agar instance dibuat melalui properti instance.
  DatabaseService._init();

  // Getter untuk mendapatkan database.
  // Jika database sudah dibuka, gunakan koneksi yang tersimpan.
  // Jika belum, inisialisasi database terlebih dahulu.
  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('artory.db');
    return _database!;
  }

  // Membuat atau membuka file database SQLite.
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

  // Membuat tabel favorites ketika database pertama kali dibuat.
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

  // Memperbarui struktur database jika versi database berubah.
  Future<void> _upgradeDB(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      // Mengganti nama tabel lama agar datanya tidak langsung hilang.
      await db.execute(
        'ALTER TABLE favorites RENAME TO favorites_old',
      );

      // Membuat tabel baru dengan kolom userId.
      await _createDB(db, newVersion);

      // Memindahkan data lama ke tabel baru.
      // userId diisi string kosong karena data lama belum memiliki userId.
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

      // Menghapus tabel lama setelah proses pemindahan data selesai.
      await db.execute('DROP TABLE favorites_old');
    }
  }

  // Menyimpan artwork ke tabel favorites milik user tertentu.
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
      // Jika kombinasi userId dan id sudah ada, data akan diganti.
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Mengambil semua favorite milik user berdasarkan userId.
  Future<List<Artwork>> getFavorites(String userId) async {
    final db = await instance.database;

    final result = await db.query(
      'favorites',
      // Tanda ? adalah placeholder untuk parameter query.
      // whereArgs mengisi placeholder tersebut dengan userId.
      where: 'userId = ?',
      whereArgs: [userId],
    );

    // Mengubah setiap baris hasil query menjadi objek Artwork.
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

  // Menghapus favorite berdasarkan ID artwork dan user pemiliknya.
  Future<void> deleteFavorite(
    int id,
    String userId,
  ) async {
    final db = await instance.database;

    await db.delete(
      'favorites',
      // Kedua kondisi harus terpenuhi agar data yang tepat terhapus.
      where: 'id = ? AND userId = ?',
      whereArgs: [id, userId],
    );
  }
}