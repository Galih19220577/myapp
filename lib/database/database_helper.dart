import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'trip_manager.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE trips (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        localId TEXT NOT NULL,
        serverId INTEGER,
        userId INTEGER NOT NULL,
        vehicleId INTEGER NOT NULL,
        startTime TEXT NOT NULL,
        startKm INTEGER NOT NULL,
        startPhotoPath TEXT,
        endTime TEXT,
        endKm INTEGER,
        endPhotoPath TEXT,
        description TEXT,
        syncStatus TEXT NOT NULL -- 'pending', 'synced'
      )
    ''');
  }

  // Fungsi untuk memasukkan trip baru
  Future<void> insertTrip(Map<String, dynamic> trip) async {
    final db = await database;
    await db.insert('trips', trip, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // Fungsi untuk mendapatkan trip yang belum sinkron
  Future<List<Map<String, dynamic>>> getPendingTrips() async {
    final db = await database;
    return await db.query('trips', where: 'syncStatus = ?', whereArgs: ['pending']);
  }

  // Fungsi untuk update status setelah sinkron
  Future<void> updateTripStatus(String localId, int serverId) async {
    final db = await database;
    await db.update(
      'trips',
      {'syncStatus': 'synced', 'serverId': serverId},
      where: 'localId = ?',
      whereArgs: [localId],
    );
  }

  // Fungsi untuk mendapatkan semua trip (untuk ditampilkan di list)
  Future<List<Map<String, dynamic>>> getAllTrips() async {
    final db = await database;
    return await db.query('trips', orderBy: "startTime DESC");
  }
}