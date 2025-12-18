import '../database/app_database.dart';
import '../models/clase_model.dart';

class ClaseDao {
  static Future<int> insert(Clase clase) async {
    final db = await AppDatabase.database;
    return await db.insert(Clase.tableName, clase.toMap());
  }

  static Future<List<Clase>> getClases() async {
    final db = await AppDatabase.database;
    final result = await db.query(Clase.tableName);
    return result.map((m) => Clase.fromMap(m)).toList();
  }

  static Future<Clase?> getClaseById(int id) async {
    final db = await AppDatabase.database;
    final result = await db.query(
      Clase.tableName,
      where: 'id = ?',
      whereArgs: [id],
    );

    if (result.isNotEmpty) return Clase.fromMap(result.first);
    return null;
  }

  static Future<int> update(Clase clase) async {
    final db = await AppDatabase.database;
    return db.update(
      Clase.tableName,
      clase.toMap(),
      where: 'id = ?',
      whereArgs: [clase.id],
    );
  }

  static Future<int> delete(int id) async {
    final db = await AppDatabase.database;
    return db.delete(
      Clase.tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
