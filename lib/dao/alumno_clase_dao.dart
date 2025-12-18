import '../database/app_database.dart';
import '../models/alumno_clase_model.dart';

class AlumnoClaseDao {
  static Future<int> insert(AlumnoClase ac) async {
    final db = await AppDatabase.database;
    return db.insert(AlumnoClase.tableName, ac.toMap());
  }

  static Future<List<AlumnoClase>> getByAlumno(int alumnoId) async {
    final db = await AppDatabase.database;
    final result = await db.query(
      AlumnoClase.tableName,
      where: 'alumno_id = ?',
      whereArgs: [alumnoId],
    );
    return result.map((m) => AlumnoClase.fromMap(m)).toList();
  }

  static Future<int> delete(int id) async {
    final db = await AppDatabase.database;
    return db.delete(
      AlumnoClase.tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
