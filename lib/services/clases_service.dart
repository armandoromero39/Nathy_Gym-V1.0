// lib/services/clases_service.dart
import '../database/app_database.dart';
import '../models/clase_model.dart';
import '../models/alumno_model.dart';

class ClasesService {
  /// Devuelve todas las clases
  static Future<List<Clase>> getClases() async {
    final db = await AppDatabase.database;
    final data = await db.query('clases', orderBy: 'nombre ASC');
    return data.map((e) => Clase.fromMap(e)).toList();
  }

  /// Inscribe un alumno en una clase (inserta en alumno_clase)
  static Future<void> inscribirAlumno(int alumnoId, int claseId) async {
    final db = await AppDatabase.database;
    await db.insert('alumno_clase', {
      'alumno_id': alumnoId,
      'clase_id': claseId,
      'fecha_inscripcion': DateTime.now().toIso8601String(),
    });
  }

  /// Devuelve la lista de alumnos inscriptos en la clase (join)
  static Future<List<Alumno>> getAlumnosInscritos(int claseId) async {
    final db = await AppDatabase.database;
    final data = await db.rawQuery('''
      SELECT a.*
      FROM alumno_clase ac
      INNER JOIN alumnos a ON a.id = ac.alumno_id
      WHERE ac.clase_id = ?
      ORDER BY a.nombre ASC
    ''', [claseId]);

    return data.map((e) => Alumno.fromMap(e)).toList();
  }

  //Necesitamos una forma fácil de obtener una clase individual por ID:
  static Future<Clase?> getClasePorId(int id) async {
  final db = await AppDatabase.database;
  final res = await db.query("clases", where: "id = ?", whereArgs: [id]);

  if (res.isEmpty) return null;
  return Clase.fromMap(res.first);
}

static Future<List<Clase>> getClasesDelDia() async {
  final db = await AppDatabase.database;

  final diaSemana = [
    "Lunes",
    "Martes",
    "Miércoles",
    "Jueves",
    "Viernes",
    "Sábado",
    "Domingo"
  ][DateTime.now().weekday - 1];

  final data = await db.query(
    "clases",
    where: "horario LIKE ?",
    whereArgs: ["%$diaSemana%"],
    orderBy: "horario ASC",
  );

  return data.map((e) => Clase.fromMap(e)).toList();
}



}
