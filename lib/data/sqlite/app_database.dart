import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../../domain/models/user.dart';
import '../password_hasher.dart';
const _dbName = 'cargo.db';
const _dbVersion = 1;
const adminPhone = '99288844';
const adminPassword = 'admin1234';

Future<Database> openAppDatabase({DatabaseFactory? factory, String? path}) async {
  final f = factory ?? databaseFactory;
  final dbPath = path ?? p.join(await f.getDatabasesPath(), _dbName);
  return f.openDatabase(
    dbPath,
    options: OpenDatabaseOptions(
      version: _dbVersion,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE users(
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            phone TEXT NOT NULL UNIQUE,
            password_hash TEXT NOT NULL,
            salt TEXT NOT NULL,
            role TEXT NOT NULL
          )''');
        await db.execute('''
          CREATE TABLE cargos(
            id TEXT PRIMARY KEY,
            user_id TEXT NOT NULL REFERENCES users(id),
            track_code TEXT NOT NULL UNIQUE,
            description TEXT NOT NULL,
            weight REAL,
            price INTEGER,
            status TEXT NOT NULL,
            created_at TEXT NOT NULL
          )''');
        await db.execute('''
          CREATE TABLE cargo_history(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            cargo_id TEXT NOT NULL REFERENCES cargos(id) ON DELETE CASCADE,
            status TEXT NOT NULL,
            changed_at TEXT NOT NULL
          )''');
        await _insertAdmin(db);
      },
    ),
  );
}
Future<void> _insertAdmin(Database db) async {
  const admin = User(
    id: 'admin',
    name: 'Админ',
    phone: adminPhone,
    role: UserRole.admin,
  );
  final salt = PasswordHasher.generateSalt();
  await db.insert('users', {
    ...admin.toMap(),
    'password_hash': PasswordHasher.hash(adminPassword, salt),
    'salt': salt,
  });
}