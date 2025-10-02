import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';

class AuthRepository {
  final AppDatabase db;
  AuthRepository(this.db);

  Future<int?> login(String username, String password) async {
    final user = await db.getUserByUsername(username);
    if (user == null) return null;
    final hash = sha256.convert(utf8.encode(password)).toString();
    if (user.passwordHash == hash) return user.id;
    return null;
  }

  Future<int?> register(String username, String password) async {
    final existing = await db.getUserByUsername(username);
    if (existing != null) return null;

    final hash = sha256.convert(utf8.encode(password)).toString();
    final userId = await db.insertUser(
      UsersCompanion.insert(username: username, passwordHash: hash),
    );

    // 🔹 Insert dummy items for this new user
    final categories = ['Books', 'Gadgets', 'Art', 'Tech'];
    for (final category in categories) {
      await db.insertItem(
        ItemsCompanion.insert(
          userId: userId,
          name: '$category Sample Item 1',
          category: category,
          value: const Value(100),
        ),
      );
      await db.insertItem(
        ItemsCompanion.insert(
          userId: userId,
          name: '$category Sample Item 2',
          category: category,
          value: const Value(200),
        ),
      );
    }

    return userId;
  }
}
