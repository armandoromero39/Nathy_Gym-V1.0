// lib/services/alumno_clase_service.dart
//import 'package:sqflite/utils/utils.dart' as Sflite;

import '../database/app_database.dart';

class AlumnoClaseService {
  /// Inscribe un alumno en una clase
  static Future<void> inscribirAlumno(int alumnoId, int claseId) async {
    final db = await AppDatabase.database;
    await db.insert('alumno_clase', {
      'alumno_id': alumnoId,
      'clase_id': claseId,
      'fecha_inscripcion': DateTime.now().toLocal().toIso8601String(),
    });
  }

  /// Devuelve lista de alumnos inscriptos en una clase (joins)
  static Future<List<Map<String, dynamic>>> getAlumnosPorClase(int claseId) async {
    final db = await AppDatabase.database;

    return await db.rawQuery("""
      SELECT alumno_clase.id, alumnos.nombre, alumno_clase.fecha_inscripcion
      FROM alumno_clase
      INNER JOIN alumnos ON alumnos.id = alumno_clase.alumno_id
      WHERE alumno_clase.clase_id = ?
      ORDER BY alumnos.nombre ASC
    """, [claseId]);
  }

  /// Devuelve las clases en las que está inscripto un alumno
  static Future<List<Map<String, dynamic>>> getClasesPorAlumno(int alumnoId) async {
    final db = await AppDatabase.database;
    final data = await db.rawQuery("""
      SELECT ac.*, c.nombre AS clase_nombre, c.horario
      FROM alumno_clase ac
      INNER JOIN clases c ON c.id = ac.clase_id
      WHERE ac.alumno_id = ?
      ORDER BY ac.fecha_inscripcion DESC
    """, [alumnoId]);
    return data;
  }

  /// Eliminar inscripción
  static Future<void> eliminarInscripcion(int id) async {
    final db = await AppDatabase.database;
    await db.delete('alumno_clase', where: 'id = ?', whereArgs: [id]);
  }

  static Future<int> contarInscriptosEnClase(int claseId) async {
  final db = await AppDatabase.database;

  try {
    final res = await db.rawQuery(
      "SELECT COUNT(*) AS total FROM alumno_clase WHERE clase_id = ?",
      [claseId],
    );

    if (res.isEmpty) return 0;

    final valor = res.first["total"];

    if (valor == null) return 0;
    if (valor is int) return valor;
    if (valor is num) return valor.toInt();

    return int.tryParse(valor.toString()) ?? 0;
  } catch (e) {
    return 0;
  }
}

static Future<bool> alumnoYaInscripto(int alumnoId, int claseId) async {
  final db = await AppDatabase.database;

  final res = await db.rawQuery(
    "SELECT COUNT(*) AS total FROM alumno_clase WHERE alumno_id = ? AND clase_id = ?",
    [alumnoId, claseId],
  );

  final total = res.first['total'];
  final count = (total is num) ? total.toInt() : int.tryParse(total.toString()) ?? 0;

  return count > 0;
}


}


