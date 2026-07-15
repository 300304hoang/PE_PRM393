import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/user.dart';
import '../repositories/in_memory_user_repository.dart';
import '../repositories/sqlite_user_repository.dart';
import '../repositories/web_user_repository.dart';
import '../repositories/user_repository.dart';

part 'user_view_model.g.dart';

class UserState {
  final List<UserModel> items;
  final bool isLoading;

  const UserState({
    this.items = const <UserModel>[],
    this.isLoading = false,
  });

  UserState copyWith({
    List<UserModel>? items,
    bool? isLoading,
  }) {
    return UserState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

@riverpod
UserRepository userRepository(UserRepositoryRef ref) {
  if (kIsWeb) {
    return WebUserRepository();
  }
  
  // Platform.environment is only safe to access on non-web platforms
  final isTest = Platform.environment.containsKey('FLUTTER_TEST');
  if (isTest) {
    return InMemoryUserRepository();
  }
  
  return SqliteUserRepository();
}

@riverpod
class UserViewModel extends _$UserViewModel {
  @override
  UserState build() {
    // We can't use async here directly in build for Notifier, 
    // but we can trigger the load.
    Future.microtask(() => loadUsers());
    return const UserState(isLoading: true);
  }

  UserRepository get repository => ref.read(userRepositoryProvider);

  Future<void> loadUsers() async {
    final list = await repository.getUsers();
    state = UserState(items: list, isLoading: false);
  }

  Future<void> addUser({
    required String fullName,
    required String email,
    required String avatar,
  }) async {
    final newId = state.items.isEmpty
        ? 1
        : state.items.map((u) => u.id).reduce(max) + 1;
    final newUser = UserModel(
      id: newId,
      fullName: fullName,
      email: email,
      avatar: avatar,
    );
    await repository.addUser(newUser);
    await loadUsers();
  }

  Future<void> updateUser(UserModel user) async {
    await repository.updateUser(user);
    await loadUsers();
  }

  Future<void> deleteUser(int id) async {
    await repository.deleteUser(id);
    await loadUsers();
  }
}
