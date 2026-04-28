import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  static final AppDatabase _instance = AppDatabase._internal();
  static Database? _database;

  factory AppDatabase() => _instance;

  AppDatabase._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), 'pdsa_audit.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE usuarios (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nome TEXT,
            email TEXT,
            senha TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE auditorias (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nome_granja TEXT,
            municipio TEXT,
            responsavel_tecnico TEXT,
            status TEXT,
            data_solicitacao TEXT
          )
        ''');

        // Inserir usuário padrão
        await db.insert('usuarios', {
          'nome': 'Responsável Técnico',
          'email': 'rt@pdsa.com',
          'senha': '123456'
        });

        // Inserir dados de exemplo
        final auditoriasExemplo = [
          {
            'nome_granja': 'Granja São Pedro',
            'municipio': 'Santa Maria',
            'responsavel_tecnico': 'João Silva',
            'status': 'EM EDIÇÃO',
            'data_solicitacao': '20/04/2026'
          },
          {
            'nome_granja': 'Granja Boa Vista',
            'municipio': 'Cruz Alta',
            'responsavel_tecnico': 'Maria Oliveira',
            'status': 'ENVIADA PARA ANÁLISE',
            'data_solicitacao': '22/04/2026'
          },
          {
            'nome_granja': 'Granja Modelo',
            'municipio': 'Caxias do Sul',
            'responsavel_tecnico': 'Pedro Santos',
            'status': 'CORREÇÃO SOLICITADA',
            'data_solicitacao': '24/04/2026'
          },
          {
            'nome_granja': 'Granja Esperança',
            'municipio': 'Passo Fundo',
            'responsavel_tecnico': 'Ana Costa',
            'status': 'APROVADA',
            'data_solicitacao': '26/04/2026'
          },
        ];

        for (var audit in auditoriasExemplo) {
          await db.insert('auditorias', audit);
        }
      },
    );
  }
}
