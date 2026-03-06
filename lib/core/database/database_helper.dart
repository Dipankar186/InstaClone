import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('posts.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE posts ADD COLUMN comments TEXT');
    }
  }

  Future _createDB(Database db, int version) async {
    // 3️⃣ DATABASE STRUCTURE (SQFLITE)
    // Create a table called "posts"
    // Columns:
    // id (TEXT PRIMARY KEY)
    // content (TEXT)
    // mediaPaths (TEXT) // JSON list
    // visibility (TEXT)
    // createdAt (INTEGER)
    
    // Add bonus fields: likes, isDraft, commentsCount
    
    await db.execute('''
CREATE TABLE posts (
  id TEXT PRIMARY KEY,
  content TEXT,
  mediaPaths TEXT,
  visibility TEXT,
  createdAt INTEGER,
  likes INTEGER DEFAULT 0,
  isDraft INTEGER DEFAULT 0,
  comments TEXT
)
''');
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }
}
