import '../models/promo_model.dart';
import '../database/app_database.dart';

class PromoService {
  // ----------------------------------------------------------------------
  // 📌 Obtener todas las promos activas
  // ----------------------------------------------------------------------
  static Future<List<Promo>> getPromos() async {
    final db = await AppDatabase.database;

    final data = await db.query(
      "promos",
      where: "activa = 1",
      orderBy: "id DESC",
    );

    return data.map((e) => Promo.fromMap(e)).toList();
  }

  // ----------------------------------------------------------------------
  // 📌 Obtener una promo por ID
  // ----------------------------------------------------------------------
  static Future<Promo?> getPromoById(int id) async {
    final db = await AppDatabase.database;

    final data = await db.query(
      "promos",
      where: "id = ?",
      whereArgs: [id],
    );

    if (data.isEmpty) return null;

    return Promo.fromMap(data.first);
  }

  // ----------------------------------------------------------------------
  // 📌 Crear promo
  // ----------------------------------------------------------------------
  static Future<int> insertPromo(Promo promo) async {
    final db = await AppDatabase.database;
    return await db.insert("promos", promo.toMap());
  }

  // ----------------------------------------------------------------------
  // 📌 Actualizar promo
  // ----------------------------------------------------------------------
  static Future<int> updatePromo(Promo promo) async {
    final db = await AppDatabase.database;
    return await db.update(
      "promos",
      promo.toMap(),
      where: "id = ?",
      whereArgs: [promo.id],
    );
  }

  // ----------------------------------------------------------------------
  // 📌 Eliminar promo (lógico)
  // ----------------------------------------------------------------------
  static Future<int> deletePromo(int id) async {
    final db = await AppDatabase.database;

    return await db.update(
      "promos",
      {"activa": 0},
      where: "id = ?",
      whereArgs: [id],
    );
  }

  // ======================================================================
  // =======================  INSCRIPCIONES  ===============================
  // ======================================================================

  // ----------------------------------------------------------------------
  // 📌 Listar alumnos inscriptos a una promo
  // ----------------------------------------------------------------------
  static Future<List<Map<String, dynamic>>> getAlumnosInscriptos(int promoId) async {
    final db = await AppDatabase.database;

    final data = await db.rawQuery("""
      SELECT ap.id AS id, a.nombre, ap.fecha_inscripcion
      FROM alumno_promo ap
      INNER JOIN alumnos a ON a.id = ap.alumno_id
      WHERE ap.promo_id = ?
      ORDER BY a.nombre ASC
    """, [promoId]);

    return data;
  }

  // ----------------------------------------------------------------------
  // 📌 Inscribir alumno a promo
  // ----------------------------------------------------------------------
static Future<bool> inscribirAlumno(int alumnoId, int promoId) async {
  final db = await AppDatabase.database;

  try {
    await db.insert(
      "alumno_promo",
      {
        "alumno_id": alumnoId,
        "promo_id": promoId,
        "fecha_inscripcion": DateTime.now().toIso8601String(),
      },
    );
    return true;
  } catch (e) {
    return false;
  }
}


  // ----------------------------------------------------------------------
  // 📌 Verificar si un alumno YA está inscripto
  // ----------------------------------------------------------------------
  static Future<bool> alumnoYaInscripto(int alumnoId, int promoId) async {
    final db = await AppDatabase.database;

    final data = await db.query(
      "alumno_promo",
      where: "alumno_id = ? AND promo_id = ?",
      whereArgs: [alumnoId, promoId],
    );

    return data.isNotEmpty;
  }

  // ----------------------------------------------------------------------
  // 📌 Eliminar inscripción
  // ----------------------------------------------------------------------
  static Future<int> eliminarInscripcion(int id) async {
    final db = await AppDatabase.database;

    return await db.delete(
      "alumno_promo",
      where: "id = ?",
      whereArgs: [id],
    );
  }
}
