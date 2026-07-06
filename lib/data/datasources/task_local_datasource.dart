import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';
import '../models/task_model.dart';

/// Handles all direct SQLite queries for the tasks table.
class TaskLocalDatasource {
  final DatabaseHelper _dbHelper;

  TaskLocalDatasource(this._dbHelper);

  Future<Database> get _db => _dbHelper.database;

  Future<List<TaskModel>> getAllTasks() async {
    final db = await _db;
    final rows = await db.query(
      TaskModel.table,
      orderBy: 'created_at DESC',
    );
    return rows.map(TaskModel.fromMap).toList();
  }

  Future<TaskModel?> getTaskById(int id) async {
    final db = await _db;
    final rows = await db.query(
      TaskModel.table,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return TaskModel.fromMap(rows.first);
  }

  Future<int> createTask(TaskModel task) async {
    final db = await _db;
    return db.insert(
      TaskModel.table,
      task.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateTask(TaskModel task) async {
    final db = await _db;
    await db.update(
      TaskModel.table,
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  Future<void> deleteTask(int id) async {
    final db = await _db;
    await db.delete(TaskModel.table, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> completeTask(int id, {required bool isCompleted}) async {
    final db = await _db;
    await db.update(
      TaskModel.table,
      {'is_completed': isCompleted ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
