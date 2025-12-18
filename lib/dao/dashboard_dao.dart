import '../database/app_database.dart';

class DashboardDao {
  static Future<int> getTotalAlumnosActivos() async {
    final db = await AppDatabase.database;
    final res = await db.rawQuery(
        "SELECT COUNT(*) as total FROM alumnos WHERE activo = 1");
    return res.first['total'] as int;
  }

static Future<double> getIngresosDelMes() async {
    final db = await AppDatabase.database;

    final ahora = DateTime.now();
    final mes = ahora.month;
    final ano = ahora.year;

    // Fecha inicial y final del mes
    final inicioMes = DateTime(ano, mes, 1).toIso8601String();
    final finMes = DateTime(ano, mes + 1, 0, 23, 59, 59).toIso8601String();

    final result = await db.rawQuery("""
      SELECT SUM(monto) AS total
      FROM pagos
      WHERE fecha_pago >= ? AND fecha_pago <= ?
    """, [inicioMes, finMes]);

    final total = result.first["total"];
    return (total is num) ? total.toDouble() : 0.0;
  }


  static Future<int> getAlumnosConPagosVencidos() async {
    final db = await AppDatabase.database;
    final res = await db.rawQuery('''
      SELECT COUNT(*) as total
      FROM alumnos a
      LEFT JOIN (
        SELECT alumno_id, MAX(fecha_pago) as ultimo
        FROM pagos
        GROUP BY alumno_id
      ) p ON p.alumno_id = a.id
      WHERE a.activo = 1
        AND (
           p.ultimo IS NULL -- 1. Nunca ha pagado
           OR 
           (julianday('now') - julianday(p.ultimo)) > 30 -- 2. Pago vencido
        )
    ''');
    return res.first['total'] as int;
  }
}
