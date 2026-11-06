import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../domain/question.dart';
import 'seed.dart';

class QuestionStore {
  final Database db;
  QuestionStore(this.db);
  static Future<QuestionStore> open({DatabaseFactory? factory, String? path}) async {
    final f = factory ?? databaseFactory;
    final dbPath = path ?? p.join(await f.getDatabasesPath(), 'kosmoquiz.db');
    final db = await f.openDatabase(dbPath, options: OpenDatabaseOptions(
      version: 1,
      onCreate: (db, _) async {
        await db.execute('''CREATE TABLE questions (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          text TEXT NOT NULL, a0 TEXT NOT NULL, a1 TEXT NOT NULL,
          a2 TEXT NOT NULL, a3 TEXT NOT NULL,
          correct_index INTEGER NOT NULL CHECK(correct_index BETWEEN 0 AND 3),
          built_in INTEGER NOT NULL DEFAULT 0 CHECK(built_in IN (0,1)))''');
        final batch = db.batch();
        for (final q in seedQuestions) { batch.insert('questions', q.toMap()); }
        await batch.commit(noResult:true);
      },
    ));
    return QuestionStore(db);
  }
  Future<List<Question>> round() async => (await db.rawQuery(
    'SELECT * FROM questions ORDER BY RANDOM() LIMIT 10',
  )).map(Question.fromMap).toList();
  Future<List<Question>> listOwn({int offset=0, int limit=20}) async => (await db.query(
    'questions', where:'built_in = 0', orderBy:'id DESC', limit:limit, offset:offset,
  )).map(Question.fromMap).toList();
  Future<int> countOwn() async => Sqflite.firstIntValue(await db.rawQuery(
    'SELECT COUNT(*) FROM questions WHERE built_in = 0',
  )) ?? 0;
  Future<int> save(Question q) async {
    if (q.builtIn) throw StateError('Nie można zmienić pytań wbudowanych.');
    final map = q.toMap()..remove('id');
    if (q.id == null) return db.insert('questions', map);
    final count = await db.update('questions', map,
      where:'id = ? AND built_in = 0', whereArgs:[q.id]);
    if (count != 1) throw StateError('Pytanie nie istnieje.');
    return q.id!;
  }
  Future<void> delete(int id) async {
    final count = await db.delete('questions', where:'id = ? AND built_in = 0', whereArgs:[id]);
    if (count != 1) throw StateError('Nie można usunąć pytania.');
  }
  Future<void> close() => db.close();
}
