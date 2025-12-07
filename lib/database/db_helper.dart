import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DBHelper {
  static Database? _db;

  Future<Database> get db async {
    if (_db != null) {
      return _db!;
    }
    _db = await initDatabase();
    return _db!;
  }

  Future<Database> initDatabase() async {
    String databasePath = await getDatabasesPath();
    String path = join(databasePath, 'football_users.db');

    return await openDatabase(
      path,
      version: 3,
      onCreate: _createTable,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _createTable(Database db, int version) async {
    // Keep users table for backward compatibility (not used with Firebase Auth)
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT UNIQUE,
        password TEXT
      )
    ''');

    // User progress table with userId
    await db.execute('''
      CREATE TABLE user_progress(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId TEXT NOT NULL,
        tutorialId TEXT NOT NULL,
        completed INTEGER DEFAULT 0,
        UNIQUE(userId, tutorialId)
      )
    ''');

    // Challenges table with userId and firestoreId
    await db.execute('''
      CREATE TABLE challenges(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId TEXT NOT NULL,
        firestoreId TEXT,
        title TEXT,
        description TEXT,
        isCompleted INTEGER DEFAULT 0,
        rewardPoints INTEGER DEFAULT 0,
        type TEXT,
        createdAt TEXT
      )
    ''');

    // User profile table with userId
    await db.execute('''
      CREATE TABLE user_profile(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId TEXT UNIQUE NOT NULL,
        name TEXT,
        email TEXT,
        photo TEXT,
        xp INTEGER DEFAULT 0,
        level INTEGER DEFAULT 1
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS user_progress(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          tutorialId TEXT,
          completed INTEGER DEFAULT 0
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS challenges(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT,
          description TEXT,
          isCompleted INTEGER DEFAULT 0,
          rewardPoints INTEGER DEFAULT 0,
          type TEXT,
          createdAt TEXT
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS user_profile(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT,
          email TEXT,
          photo TEXT,
          xp INTEGER DEFAULT 0,
          level INTEGER DEFAULT 1
        )
      ''');
    }

    if (oldVersion < 3) {
      // Migrate to version 3: Add userId columns
      try {
        // Add userId to user_progress if it doesn't exist
        await db.execute('''
          ALTER TABLE user_progress ADD COLUMN userId TEXT
        ''');
      } catch (e) {
        // Column might already exist
      }

      try {
        // Add userId and firestoreId to challenges if they don't exist
        await db.execute('''
          ALTER TABLE challenges ADD COLUMN userId TEXT
        ''');
        await db.execute('''
          ALTER TABLE challenges ADD COLUMN firestoreId TEXT
        ''');
      } catch (e) {
        // Columns might already exist
      }

      try {
        // Add userId to user_profile if it doesn't exist
        await db.execute('''
          ALTER TABLE user_profile ADD COLUMN userId TEXT
        ''');
      } catch (e) {
        // Column might already exist
      }
    }
  }

  Future<int> saveUser(String email, String password) async {
    var dbClient = await db;
    return await dbClient.insert('users', {
      'email': email,
      'password': password,
    });
  }

  Future<Map<String, dynamic>?> getUser(String email, String password) async {
    var dbClient = await db;
    List<Map<String, dynamic>> result = await dbClient.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );

    if (result.isNotEmpty) {
      return result.first;
    }
    return null;
  }
}
