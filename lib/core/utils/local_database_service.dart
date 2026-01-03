import 'package:hive_flutter/hive_flutter.dart';

/// Service for local database operations using Hive.
class LocalDatabaseService {
  static const String passwordBoxName = 'password_accounts';

  /// Initialize Hive for Flutter.
  Future<void> init() async {
    await Hive.initFlutter();
  }

  /// Open a box with the given name.
  Future<Box<Map>> openPasswordBox() async {
    return Hive.openBox<Map>(passwordBoxName);
  }
}
