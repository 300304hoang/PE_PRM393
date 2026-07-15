import '../models/user.dart';
import 'database_helper.dart';
import 'user_repository.dart';

class SqliteUserRepository implements UserRepository {
  final dbHelper = DatabaseHelper.instance;

  @override
  Future<List<UserModel>> getUsers() async {
    final db = await dbHelper.database;
    final result = await db.query('users');
    return result.map((json) => UserModel(
      id: json['id'] as int,
      fullName: json['fullName'] as String,
      email: json['email'] as String,
      avatar: json['avatar'] as String,
    )).toList();
  }

  @override
  Future<void> addUser(UserModel user) async {
    final db = await dbHelper.database;
    await db.insert('users', {
      'fullName': user.fullName,
      'email': user.email,
      'avatar': user.avatar,
    });
  }

  @override
  Future<void> updateUser(UserModel user) async {
    final db = await dbHelper.database;
    await db.update(
      'users',
      {
        'fullName': user.fullName,
        'email': user.email,
        'avatar': user.avatar,
      },
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  @override
  Future<void> deleteUser(int id) async {
    final db = await dbHelper.database;
    await db.delete(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
