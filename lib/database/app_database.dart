import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class AppDatabase {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('gimnasio.db');
    return _database!;
  }

  static Null get instance => null;

  static Future<Database> _initDB(String fileName) async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, fileName);

    return await openDatabase(path, version: 1, onCreate: _createTables);
  }

  static Future _createTables(Database db, int version) async {
    // Acá crearemos las tablas
    await db.execute("""
      CREATE TABLE alumnos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        telefono TEXT,
        email TEXT,
        fecha_ingreso TEXT,
        activo INTEGER DEFAULT 1
      );
    """);

    await db.execute("""
      CREATE TABLE clases (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        descripcion TEXT,
        horario TEXT,
        cupo INTEGER
      );
    """);

    await db.execute("""
      CREATE TABLE pagos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        alumno_id INTEGER NOT NULL,
        monto REAL NOT NULL,
        fecha_pago TEXT NOT NULL,
        mes_correspondiente TEXT NOT NULL,
        metodo TEXT,
        observacion TEXT,
        FOREIGN KEY (alumno_id) REFERENCES alumnos(id)
      );
    """);

    await db.execute("""
      CREATE TABLE alumno_clase (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        alumno_id INTEGER NOT NULL,
        clase_id INTEGER NOT NULL,
        fecha_inscripcion TEXT NOT NULL,
        FOREIGN KEY (alumno_id) REFERENCES alumnos(id),
        FOREIGN KEY (clase_id) REFERENCES clases(id)
      );
    """);

    // PROMOS
    await db.execute("""
      CREATE TABLE promos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        descripcion TEXT,
        precio REAL NOT NULL,
        clases_incluidas TEXT,
        fecha_inicio TEXT,
        fecha_fin TEXT,
        activa INTEGER DEFAULT 1
      );
    """);

    await db.execute("""
      CREATE TABLE alumno_promo (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        alumno_id INTEGER NOT NULL,
        promo_id INTEGER NOT NULL,
        fecha_inscripcion TEXT NOT NULL,
        FOREIGN KEY (alumno_id) REFERENCES alumnos(id),
        FOREIGN KEY (promo_id) REFERENCES promos(id)
      );
    """);
  }
}
