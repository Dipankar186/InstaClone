import '../../core/database/database_helper.dart';
import '../models/post_model.dart';
import 'package:sqflite/sqflite.dart';

class PostRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // Save the post to Sqflite
  Future<void> addPost(PostModel post) async {
    final db = await _dbHelper.database;
    await db.insert(
      'posts',
      post.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Load posts when app starts
  Future<List<PostModel>> loadPosts() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'posts',
      orderBy: 'createdAt DESC',
    );

    return List.generate(maps.length, (i) {
      return PostModel.fromMap(maps[i]);
    });
  }

  // Function to delete post
  Future<void> deletePost(String id) async {
    final db = await _dbHelper.database;
    await db.delete(
      'posts',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Function to update post (e.g. toggle likes)
  Future<void> updatePost(PostModel post) async {
    final db = await _dbHelper.database;
    await db.update(
      'posts',
      post.toMap(),
      where: 'id = ?',
      whereArgs: [post.id],
    );
  }
}
