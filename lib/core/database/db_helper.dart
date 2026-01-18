import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../models/analysis_record.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('gems.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    final idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    final textType = 'TEXT NOT NULL';
    final nullableTextType = 'TEXT';

    await db.execute('''
CREATE TABLE history ( 
  id $idType, 
  query $textType,
  answer $textType,
  createdAt $textType,
  source $nullableTextType
  )
''');
  }

  Future<AnalysisRecord> create(AnalysisRecord record) async {
    final db = await instance.database;
    final id = await db.insert('history', record.toMap());
    return AnalysisRecord(
      id: id,
      query: record.query,
      answer: record.answer,
      createdAt: record.createdAt,
      source: record.source,
    );
  }

  Future<List<AnalysisRecord>> readAllRecords() async {
    final db = await instance.database;
    final orderBy = 'createdAt DESC';
    final result = await db.query('history', orderBy: orderBy);

    return result.map((json) => AnalysisRecord.fromMap(json)).toList();
  }

  Future<int> delete(int id) async {
    final db = await instance.database;
    return await db.delete(
      'history',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
