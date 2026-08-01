import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('inventario_sato_v3.db');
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

  Future _createDB(Database db, int version) async {
    // Tabla para almacenar los registros de escaneo offline
    await db.execute('''
    CREATE TABLE escaneos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        local TEXT NOT NULL,
        inventario_id INTEGER NOT NULL,
        metro TEXT NOT NULL,
        codigo_producto TEXT NOT NULL,
        fecha TEXT NOT NULL,
        cantidad REAL NOT NULL
    )
    ''');
    
  }

  // --- MÉTODOS CRUD ---

  // 1. Insertar un nuevo producto escaneado
  Future<int> insertEscaneo(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert('escaneos', row);
  }

  // 2. Leer todos los registros de un metro/pasillo específico
  Future<List<Map<String, dynamic>>> getEscaneosPorMetro(String metro) async {
    final db = await instance.database;
    return await db.query(
      'escaneos',
      where: 'metro = ?',
      whereArgs: [metro],
    );
  }

  // 3. Eliminar un registro específico (botón de basurero en la UI)
  Future<int> deleteEscaneo(int id) async {
    final db = await instance.database;
    return await db.delete(
      'escaneos',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // 4. Vaciar todos los registros de un metro (Después de sincronizar con éxito)
  Future<int> clearMetro(String metro) async {
    final db = await instance.database;
    return await db.delete(
      'escaneos',
      where: 'metro = ?',
      whereArgs: [metro],
    );
  }
}