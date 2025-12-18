import '../database/app_database.dart';
import '../models/alumno_promo_model.dart';

class AlumnoPromoDao {
  static Future<int> insert(AlumnoPromo ap) async {
    final db = await AppDatabase.database;
    return db.insert(AlumnoPromo.tableName, ap.toMap());
  }

  static Future<List<AlumnoPromo>> getByAlumno(int alumnoId) async {
    final db = await AppDatabase.database;
    final result = await db.query(
      AlumnoPromo.tableName,
      where: 'alumno_id = ?',
      whereArgs: [alumnoId],
    );

    return result.map((m) => AlumnoPromo.fromMap(m)).toList();
  }

  static Future<int> delete(int id) async {
    final db = await AppDatabase.database;
    return db.delete(
      AlumnoPromo.tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
