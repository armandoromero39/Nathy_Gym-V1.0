import '../database/app_database.dart';
import '../models/alumno_model.dart';

class AlumnoDao {
  // ➤ INSERTAR alumno
  static Future<int> insertAlumno(Alumno alumno) async {
    final db = await AppDatabase.database;
    return await db.insert(
      Alumno.tableName,
      alumno.toMap(),
    );
  }

  // ➤ OBTENER todos los alumnos
  static Future<List<Alumno>> getAlumnos() async {
    final db = await AppDatabase.database;
    final result = await db.query(Alumno.tableName);
    return result.map((map) => Alumno.fromMap(map)).toList();
  }

  // ➤ OBTENER un alumno por id
  static Future<Alumno?> getAlumnoById(int id) async {
    final db = await AppDatabase.database;
    final result = await db.query(
      Alumno.tableName,
      where: 'id = ?',
      whereArgs: [id],
    );

    if (result.isNotEmpty) {
      return Alumno.fromMap(result.first);
    }
    return null;
  }

  // ➤ ACTUALIZAR alumno
  static Future<int> updateAlumno(Alumno alumno) async {
    if (alumno.id == null) {
      throw Exception("El alumno debe tener id para actualizar.");
    }

    final db = await AppDatabase.database;
    return await db.update(
      Alumno.tableName,
      alumno.toMap(),
      where: 'id = ?',
      whereArgs: [alumno.id],
    );
  }

  // ➤ ELIMINAR alumno (delete real)
  static Future<int> deleteAlumno(int id) async {
    final db = await AppDatabase.database;
    return await db.delete(
      Alumno.tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ➤ DESACTIVAR (borrado lógico)
  static Future<int> desactivarAlumno(int id) async {
    final db = await AppDatabase.database;
    return await db.update(
      Alumno.tableName,
      {'activo': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ➤ ACTIVAR alumno nuevamente
  static Future<int> activarAlumno(int id) async {
    final db = await AppDatabase.database;
    return await db.update(
      Alumno.tableName,
      {'activo': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
