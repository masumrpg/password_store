import 'package:hive_flutter/hive_flutter.dart';
import '../models/passwords_model.dart';

/// Local data source for passwords using Hive.
abstract class PasswordsLocalDataSource {
  Future<List<PasswordModel>> getAllPasswords();
  Future<PasswordModel?> getPasswordById(String id);
  Future<void> savePassword(PasswordModel password);
  Future<void> deletePassword(String id);
  Future<void> updatePassword(PasswordModel password);
}

class PasswordsLocalDataSourceImpl implements PasswordsLocalDataSource {
  static const String _boxName = 'passwords';

  Future<Box<Map>> _openBox() async {
    if (!Hive.isBoxOpen(_boxName)) {
      return Hive.openBox<Map>(_boxName);
    }
    return Hive.box<Map>(_boxName);
  }

  @override
  Future<List<PasswordModel>> getAllPasswords() async {
    final box = await _openBox();
    final passwords = <PasswordModel>[];
    for (final key in box.keys) {
      final data = box.get(key);
      if (data != null) {
        passwords.add(
          PasswordModel.fromJson(Map<String, dynamic>.from(data)),
        );
      }
    }
    return passwords;
  }

  @override
  Future<PasswordModel?> getPasswordById(String id) async {
    final box = await _openBox();
    final data = box.get(id);
    if (data != null) {
      return PasswordModel.fromJson(Map<String, dynamic>.from(data));
    }
    return null;
  }

  @override
  Future<void> savePassword(PasswordModel password) async {
    final box = await _openBox();
    await box.put(password.id, password.toJson());
  }

  @override
  Future<void> updatePassword(PasswordModel password) async {
    await savePassword(password);
  }

  @override
  Future<void> deletePassword(String id) async {
    final box = await _openBox();
    await box.delete(id);
  }
}
