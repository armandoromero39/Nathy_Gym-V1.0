import '../database/app_database.dart';
import '../models/promo_model.dart';

class PromoDao {
  static Future<int> insert(Promo promo) async {
    final db = await AppDatabase.database;
    return db.insert(Promo.tableName, promo.toMap());
  }

  static Future<List<Promo>> getPromos({bool soloActivas = false}) async {
    final db = await AppDatabase.database;

    final result = await db.query(
      Promo.tableName,
      where: soloActivas ? 'activa = 1' : null,
    );

    return result.map((m) => Promo.fromMap(m)).toList();
  }

  static Future<int> update(Promo promo) async {
    final db = await AppDatabase.database;
    return db.update(
      Promo.tableName,
      promo.toMap(),
      where: 'id = ?',
      whereArgs: [promo.id],
    );
  }

  static Future<int> desactivar(int id) async {
    final db = await AppDatabase.database;
    return db.update(
      Promo.tableName,
      {'activa': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<int> delete(int id) async {
    final db = await AppDatabase.database;
    return db.delete(
      Promo.tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
