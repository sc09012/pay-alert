import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../models/service.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    // La inicialización del factory ya no se hace aquí.
    // Se debe hacer una única vez en el main.dart para evitar errores.

    String path = join(await getDatabasesPath(), 'services.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE services(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        dueDate TEXT NOT NULL,
        amount REAL NOT NULL,
        reference TEXT,
        paymentPortalUrl TEXT,
        receiptUrl TEXT,
        isPaid INTEGER NOT NULL,
        paymentType TEXT NOT NULL,
        frequency TEXT
      )
    ''');
  }

  Future<int> insertService(Service service) async {
    Database db = await database;
    return await db.insert('services', service.toJson(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Service>> getServices() async {
    Database db = await database;
    List<Map<String, dynamic>> maps = await db.query('services');
    return List.generate(maps.length, (i) {
      return Service.fromJson(maps[i]);
    });
  }

  Future<int> updateService(Service service) async {
    Database db = await database;
    return await db.update(
      'services',
      service.toJson(),
      where: 'id = ?',
      whereArgs: [service.id],
    );
  }

  Future<int> deleteService(int id) async {
    Database db = await database;
    return await db.delete(
      'services',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}