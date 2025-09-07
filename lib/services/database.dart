import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

class DatabaseService {
  static Database? _database;

  Future<Database?> get database async {
    if (kIsWeb) return null; // No SQLite on web
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database?> _initDatabase() async {
    if (kIsWeb) return null;
    final directory = await getApplicationDocumentsDirectory();
    final path = join(directory.path, 'pos_app.db');
    return await openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE users (
            uid TEXT PRIMARY KEY,
            name TEXT,
            email TEXT,
            role TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE categories (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            description TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE products (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            price REAL,
            quantity INTEGER,
            category_id INTEGER,
            image_path TEXT,
            FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE RESTRICT
          )
        ''');
        await db.execute('''
          CREATE TABLE transactions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            date TEXT,
            total REAL,
            payment_method TEXT
          )
        ''');
      },
    );
  }

  Future<void> insertUser(Map<String, dynamic> user) async {
    if (kIsWeb) return; // Skip SQLite on web
    final db = await database;
    await db!.insert('users', user, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> insertCategory(Map<String, dynamic> category) async {
    if (kIsWeb) return;
    final db = await database;
    await db!.insert('categories', category, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Map<String, dynamic>>> getCategories() async {
    if (kIsWeb) return []; // Return empty list on web
    final db = await database;
    return await db!.query('categories');
  }

  Future<void> updateCategory(int id, Map<String, dynamic> category) async {
    if (kIsWeb) return;
    final db = await database;
    await db!.update('categories', category, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteCategory(int id) async {
    if (kIsWeb) return;
    final db = await database;
    await db!.delete('categories', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> insertProduct(Map<String, dynamic> product) async {
    if (kIsWeb) return;
    final db = await database;
    await db!.insert('products', product, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Map<String, dynamic>>> getProducts() async {
    if (kIsWeb) return [];
    final db = await database;
    return await db!.rawQuery('''
      SELECT products.*, categories.name AS category_name
      FROM products
      LEFT JOIN categories ON products.category_id = categories.id
    ''');
  }

  Future<void> updateProduct(int id, Map<String, dynamic> product) async {
    if (kIsWeb) return;
    final db = await database;
    await db!.update('products', product, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteProduct(int id) async {
    if (kIsWeb) return;
    final db = await database;
    await db!.delete('products', where: 'id = ?', whereArgs: [id]);
  }
}