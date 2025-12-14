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
      version: 4,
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

    // User progress table
    await db.execute('''
      CREATE TABLE user_progress(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId TEXT NOT NULL,
        tutorialId TEXT NOT NULL,
        completed INTEGER DEFAULT 0,
        difficulty TEXT,
        completedAt TEXT,
        UNIQUE(userId, tutorialId)
      )
    ''');

    // Challenges table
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
        category TEXT,
        targetLevel INTEGER,
        targetScore INTEGER,
        timeLimit INTEGER,
        expiryDate TEXT,
        createdAt TEXT
      )
    ''');

    // User profile table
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

    // User Stats table (For streaks, AR metrics)
    await db.execute('''
      CREATE TABLE user_stats(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId TEXT UNIQUE NOT NULL,
        currentStreak INTEGER DEFAULT 0,
        lastPracticeDate TEXT,
        totalARSessions INTEGER DEFAULT 0,
        bestARScore INTEGER DEFAULT 0,
        totalARTime INTEGER DEFAULT 0
      )
    ''');

    // Badges table
    await db.execute('''
      CREATE TABLE badges(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId TEXT NOT NULL,
        badgeId TEXT NOT NULL,
        name TEXT,
        description TEXT,
        iconPath TEXT,
        unlockedAt TEXT,
        UNIQUE(userId, badgeId)
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
       // ... existing migration logic ...
       // (Shortened for brevity assuming this block is correct in original, 
       // replacing with full content if needed or just appending new migration)
       await _migrateV2(db);
    }
    if (oldVersion < 3) {
      await _migrateV3(db);
    }
    if (oldVersion < 4) {
      // Migrate to version 4
      try {
        await db.execute('ALTER TABLE user_progress ADD COLUMN difficulty TEXT');
        await db.execute('ALTER TABLE user_progress ADD COLUMN completedAt TEXT');
        
        await db.execute('ALTER TABLE challenges ADD COLUMN category TEXT');
        await db.execute('ALTER TABLE challenges ADD COLUMN targetLevel INTEGER');
        await db.execute('ALTER TABLE challenges ADD COLUMN targetScore INTEGER');
        await db.execute('ALTER TABLE challenges ADD COLUMN timeLimit INTEGER');
        await db.execute('ALTER TABLE challenges ADD COLUMN expiryDate TEXT');

        await db.execute('''
          CREATE TABLE IF NOT EXISTS user_stats(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            userId TEXT UNIQUE NOT NULL,
            currentStreak INTEGER DEFAULT 0,
            lastPracticeDate TEXT,
            totalARSessions INTEGER DEFAULT 0,
            bestARScore INTEGER DEFAULT 0,
            totalARTime INTEGER DEFAULT 0
          )
        ''');

        await db.execute('''
          CREATE TABLE IF NOT EXISTS badges(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            userId TEXT NOT NULL,
            badgeId TEXT NOT NULL,
            name TEXT,
            description TEXT,
            iconPath TEXT,
            unlockedAt TEXT,
            UNIQUE(userId, badgeId)
          )
        ''');
      } catch (e) {
        print("Error upgrading to v4: $e");
      }
    }
  }

  // Helper for cleaner code, though not strictly necessary if inline
  Future<void> _migrateV2(Database db) async {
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

  Future<void> _migrateV3(Database db) async {
      try { await db.execute('ALTER TABLE user_progress ADD COLUMN userId TEXT'); } catch (_) {}
      try { await db.execute('ALTER TABLE challenges ADD COLUMN userId TEXT'); } catch (_) {}
      try { await db.execute('ALTER TABLE challenges ADD COLUMN firestoreId TEXT'); } catch (_) {}
      try { await db.execute('ALTER TABLE user_profile ADD COLUMN userId TEXT'); } catch (_) {}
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
