import 'package:equatable/equatable.dart';

/// Entity representing a saved password account.
class PasswordEntity extends Equatable {
  final String id;
  final String title;
  final String username;
  final String encryptedPassword;
  final String? category;
  final String? iconName;
  final String? url;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int usageCount;

  const PasswordEntity({
    required this.id,
    required this.title,
    required this.username,
    required this.encryptedPassword,
    this.category,
    this.iconName,
    this.url,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.usageCount = 0,
  });

  @override
  List<Object?> get props => [
        id,
        title,
        username,
        encryptedPassword,
        category,
        iconName,
        url,
        notes,
        createdAt,
        updatedAt,
        usageCount,
      ];
}

