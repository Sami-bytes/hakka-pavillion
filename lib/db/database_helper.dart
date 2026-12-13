import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/food_item.dart';
import 'seed_data.dart';
import '../models/order_plan.dart';

/// Single access point for the app's SQLite database.
class DatabaseHelper {
  DatabaseHelper._(); // private constructor: no one else can create one
  static final DatabaseHelper instance = DatabaseHelper._();

  static Database? _database;

  /// Opens the database the first time it is needed, then reuses it.
  Future<Database> get database async => _database ??= await _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'hakka_pavillion.db');
    return openDatabase(
      path,
      version: 1,
      // SQLite ignores foreign keys unless this is turned on per connection.
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _onCreate,
    );
  }

  /// Runs once, on first install: creates tables and seeds the menu.
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE food_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        price_cents INTEGER NOT NULL CHECK (price_cents > 0)
      )
    ''');
    await db.execute('''
      CREATE TABLE order_plans (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL UNIQUE,
        target_cents INTEGER NOT NULL CHECK (target_cents > 0)
      )
    ''');
    await db.execute('''
      CREATE TABLE order_plan_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        plan_id INTEGER NOT NULL
          REFERENCES order_plans(id) ON DELETE CASCADE,
        food_item_id INTEGER
          REFERENCES food_items(id) ON DELETE SET NULL,
        item_name TEXT NOT NULL,
        item_price_cents INTEGER NOT NULL
      )
    ''');

    // Batch = send all inserts together instead of 24 separate round trips.
    final batch = db.batch();
    for (final item in seedMenu) {
      batch.insert('food_items', item.toMap());
    }
    await batch.commit(noResult: true);
  }

  // ---------- Food items ----------

  /// Returns every menu item, alphabetically.
  Future<List<FoodItem>> getFoodItems() async {
    final db = await database;
    final rows = await db.query('food_items', orderBy: 'name');
    return rows.map(FoodItem.fromMap).toList();
  }

  // ---------- Order plans ----------

  /// Saves a plan and its items in one transaction.
  /// If a plan already exists for that date, it is replaced.
  /// Returns true if an existing plan was replaced.
  Future<bool> saveOrderPlan(OrderPlan plan) async {
    final db = await database;
    return db.transaction((txn) async {
      final existing = await txn.query(
        'order_plans',
        columns: ['id'],
        where: 'date = ?',
        whereArgs: [plan.date],
      );

      final int planId;
      if (existing.isEmpty) {
        planId = await txn.insert('order_plans', {
          'date': plan.date,
          'target_cents': plan.targetCents,
        });
      } else {
        planId = existing.first['id'] as int;
        await txn.update(
          'order_plans',
          {'target_cents': plan.targetCents},
          where: 'id = ?',
          whereArgs: [planId],
        );
        await txn.delete(
          'order_plan_items',
          where: 'plan_id = ?',
          whereArgs: [planId],
        );
      }

      for (final item in plan.items) {
        await txn.insert('order_plan_items', {
          ...item.toMap(),
          'id': null, // let SQLite assign a new id
          'plan_id': planId,
        });
      }
      return existing.isNotEmpty;
    });
  }
}