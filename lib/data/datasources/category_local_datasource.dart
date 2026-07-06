import 'package:sqflite/sqflite.dart';

import '../../app/constants/app_constants.dart';
import '../database/database_helper.dart';
import '../models/category_model.dart';

/// Handles all direct SQLite queries for the categories table.
/// Seeds default categories on first run.
class CategoryLocalDatasource {
  final DatabaseHelper _dbHelper;

  CategoryLocalDatasource(this._dbHelper);

  Future<Database> get _db => _dbHelper.database;

  /// Returns all categories, seeding defaults if the table is empty.
  Future<List<CategoryModel>> getAllCategories() async {
    final db = await _db;
    final rows = await db.query(CategoryModel.table, orderBy: 'id ASC');
    if (rows.isEmpty) {
      await _seedDefaultCategories(db);
      final seeded = await db.query(CategoryModel.table, orderBy: 'id ASC');
      return seeded.map(CategoryModel.fromMap).toList();
    }
    return rows.map(CategoryModel.fromMap).toList();
  }

  Future<int> createCategory(CategoryModel category) async {
    final db = await _db;
    return db.insert(
      CategoryModel.table,
      category.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateCategory(CategoryModel category) async {
    final db = await _db;
    await db.update(
      CategoryModel.table,
      category.toMap(),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  Future<void> deleteCategory(int id) async {
    final db = await _db;
    await db.delete(CategoryModel.table, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> _seedDefaultCategories(Database db) async {
    for (final name in AppConstants.defaultCategories) {
      await db.insert(
        CategoryModel.table,
        {'name': name},
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }
}
