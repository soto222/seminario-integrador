import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:intl/intl.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();
  DatabaseHelper._privateConstructor();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> get db => database;

  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), 'moodi.db');
    return await openDatabase(
      path,
      version: 5,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS users (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          nombre TEXT,
          apellido TEXT,
          email TEXT UNIQUE,
          apodo TEXT,
          telefono TEXT,
          contactoEmergencia TEXT,
          genero TEXT,
          edad INTEGER,
          contrasena TEXT,
          fechaNacimiento TEXT,
          uid TEXT
          );
        ''');

        await db.execute('''
          CREATE TABLE IF NOT EXISTS sesion (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            email TEXT
          );
        ''');

        await db.execute('''
          CREATE TABLE IF NOT EXISTS emociones (
            id TEXT PRIMARY KEY,
            emotion TEXT,
            note TEXT,
            date TEXT,
            email TEXT,
            sincronizado INTEGER DEFAULT 0
          );
        ''');

        await db.execute('''
          CREATE TABLE IF NOT EXISTS diario (
            id TEXT PRIMARY KEY,
            color TEXT,
            clima TEXT,
            nota TEXT,
            cartaFuturo TEXT,
            cajaGritos TEXT,
            fecha TEXT,
            email TEXT,
            sincronizado INTEGER DEFAULT 0
          );
        ''');

        await db.execute('''
          CREATE TABLE IF NOT EXISTS calendario (
            id TEXT PRIMARY KEY,
            titulo TEXT,
            fecha TEXT,
            descripcion TEXT,
            sincronizado INTEGER DEFAULT 0
          );
        ''');

        await db.execute('''
          CREATE TABLE IF NOT EXISTS desafios_estado (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            desafioId TEXT,
            fecha TEXT
          );
        ''');

        await db.execute('''
          CREATE TABLE IF NOT EXISTS historial_desafios (
            id TEXT PRIMARY KEY,
            desafioId TEXT,
            titulo TEXT,
            descripcion TEXT,
            fecha TEXT,
            sincronizado INTEGER DEFAULT 0
          );
        ''');

        await db.execute('''
            CREATE TABLE IF NOT EXISTS medicamentos (
            id TEXT PRIMARY KEY,
            nombre TEXT,
            dosis TEXT,
            frecuencia TEXT,
            observaciones TEXT,
            fechaInicio TEXT,
            fechaFin TEXT,
            email TEXT,
            sincronizado INTEGER DEFAULT 0
          );
        ''');
        await db.execute('''
            CREATE TABLE IF NOT EXISTS historial_tomas (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            medicamento_id TEXT,
            fecha TEXT,
            email TEXT
            );
          ''');

        await db.execute('''
          CREATE TABLE IF NOT EXISTS historial_medicacion (
            id TEXT PRIMARY KEY,
            medicamentoId TEXT,
            nombre TEXT,
            fecha TEXT,
            hora TEXT,
            email TEXT,
            sincronizado INTEGER DEFAULT 0
          );
        ''');
      },
    );
  }

  Future<Map<String, dynamic>?> getSession() async {
    final db = await database;
    final result = await db.query('sesion', limit: 1);
    if (result.isNotEmpty) {
      return result.first;
    }
    return null;
  }

  Future<void> clearAllData() async {
    final db = await database;
    await db.delete('emociones');
    await db.delete('diario');
    await db.delete('calendario');
    await db.delete('desafios_estado');
    await db.delete('historial_desafios');
    await db.delete('medicamentos');
    await db.delete('historial_medicacion');
  }

  // CRUD para medicamentos
  Future<void> insertMedicamento(Map<String, dynamic> medicamento) async {
    final db = await database;
    await db.insert('medicamentos', medicamento);
  }

  Future<List<Map<String, dynamic>>> getMedicamentos(String email) async {
    final db = await database;
    return await db.query(
      'medicamentos',
      where: 'email = ?',
      whereArgs: [email],
    );
  }

  Future<void> deleteMedicamento(String id) async {
    final db = await database;
    await db.delete('medicamentos', where: 'id = ?', whereArgs: [id]);
  }

  // CRUD para historial de medicación
  Future<void> insertHistorialMedicacion(Map<String, dynamic> item) async {
    final db = await database;
    await db.insert('historial_medicacion', item);
  }

  Future<List<Map<String, dynamic>>> getHistorialMedicacion(
    String email,
  ) async {
    final db = await database;
    return await db.query(
      'historial_medicacion',
      where: 'email = ?',
      whereArgs: [email],
    );
  }

  Future<void> deleteHistorialMedicacion(String id) async {
    final db = await database;
    await db.delete('historial_medicacion', where: 'id = ?', whereArgs: [id]);
  }
}
