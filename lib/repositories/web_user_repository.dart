import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import 'user_repository.dart';

class WebUserRepository implements UserRepository {
  static const String _storageKey = 'user_manager_data';

  Future<List<UserModel>> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_storageKey);
    if (data == null) return [];
    
    try {
      final List<dynamic> decoded = jsonDecode(data);
      return decoded.map((item) => UserModel.fromJson(item)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> _saveToPrefs(List<UserModel> users) async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(users.map((u) => u.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  @override
  Future<List<UserModel>> getUsers() async {
    return _loadFromPrefs();
  }

  @override
  Future<void> addUser(UserModel user) async {
    final users = await _loadFromPrefs();
    users.add(user);
    await _saveToPrefs(users);
  }

  @override
  Future<void> updateUser(UserModel user) async {
    final users = await _loadFromPrefs();
    final index = users.indexWhere((u) => u.id == user.id);
    if (index != -1) {
      users[index] = user;
      await _saveToPrefs(users);
    }
  }

  @override
  Future<void> deleteUser(int id) async {
    final users = await _loadFromPrefs();
    users.removeWhere((u) => u.id == id);
    await _saveToPrefs(users);
  }
}
