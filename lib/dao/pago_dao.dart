import '../database/app_database.dart';
import '../models/pago_model.dart';

class PagoDao {
  static Future<int> registrarPago(Pago pago) async {
    final db = await AppDatabase.database;
    return await db.insert('pagos', pago.toMap());
  }

  static Future<double> ingresosMesActual() async {
    final db = await AppDatabase.database;
    final now = DateTime.now();
    final mes = "${now.year}-${now.month.toString().padLeft(2, '0')}";

    final result = await db.rawQuery("""
      SELECT SUM(monto) AS total
      FROM pagos
      WHERE fecha_pago LIKE '$mes%'
    """);

    final total = result.first['total'];
    return total == null ? 0.0 : (total as num).toDouble();
  }

  static Future<int> pagosVencidos() async {
    final db = await AppDatabase.database;
    final now = DateTime.now();

    // alumnos sin pago del mes actual
    final mesActual = "${now.year}-${now.month.toString().padLeft(2,'0')}-01";

    final result = await db.rawQuery("""
      SELECT COUNT(*) AS cantidad
      FROM alumnos a
      WHERE activo = 1
      AND a.id NOT IN (
        SELECT alumno_id FROM pagos
        WHERE mes_correspondiente = '$mesActual'
      )
    """);

    return (result.first['cantidad'] ?? 0) as int;
  }

  static Future<List<Pago>> pagosPorAlumno(int alumnoId) async {
    final db = await AppDatabase.database;

    final data = await db.query(
      'pagos',
      where: 'alumno_id = ?',
      whereArgs: [alumnoId],
      orderBy: 'fecha_pago DESC',
    );

    return data.map((e) => Pago.fromMap(e)).toList();
  }
}
