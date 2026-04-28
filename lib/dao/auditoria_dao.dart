import '../database/app_database.dart';
import '../models/auditoria.dart';

class AuditoriaDao {
  static const String table = 'auditorias';

  Future<List<Auditoria>> findAll() async {
    final db = await AppDatabase().database;
    final List<Map<String, dynamic>> maps = await db.query(table);

    return List.generate(maps.length, (i) {
      return Auditoria.fromMap(maps[i]);
    });
  }
}
