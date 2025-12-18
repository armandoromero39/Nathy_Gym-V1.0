// lib/services/alumnos_service.dart
import '../database/app_database.dart';
import '../models/alumno_model.dart';

class AlumnosService {
  /// Devuelve la lista de alumnos ordenada por nombre
  static Future<List<Alumno>> getAlumnos() async {
    final db = await AppDatabase.database;
    final data = await db.query('alumnos', orderBy: 'nombre ASC');
    return data.map((e) => Alumno.fromMap(e)).toList();
  }

  /// Opcional: buscar un alumno por id
  static Future<Alumno?> getAlumnoById(int id) async {
    final db = await AppDatabase.database;
    final res = await db.query('alumnos', where: 'id = ?', whereArgs: [id]);
    if (res.isEmpty) return null;
    return Alumno.fromMap(res.first);
  }
}
