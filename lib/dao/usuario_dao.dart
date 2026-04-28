import 'package:sqflite/sqflite.dart';
import '../database/app_database.dart';
import '../models/usuario.dart';

class UsuarioDao {
  static const String table = 'usuarios';

  Future<int> insert(Usuario usuario) async {
    final db = await AppDatabase().database;
    return await db.insert(table, usuario.toMap());
  }

  Future<Usuario?> login(String email, String senha) async {
    final db = await AppDatabase().database;
    final List<Map<String, dynamic>> maps = await db.query(
      table,
      where: 'email = ? AND senha = ?',
      whereArgs: [email, senha],
    );

    if (maps.isNotEmpty) {
      return Usuario.fromMap(maps.first);
    }
    return null;
  }
}
