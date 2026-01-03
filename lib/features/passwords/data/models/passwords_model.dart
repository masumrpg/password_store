import '../../domain/entities/passwords_entity.dart';

/// Data model for password, with JSON serialization for Hive storage.
class PasswordModel extends PasswordEntity {
  const PasswordModel({
    required super.id,
    required super.title,
    required super.username,
    required super.encryptedPassword,
    super.category,
    super.iconName,
    super.url,
    super.notes,
    required super.createdAt,
    required super.updatedAt,
    super.usageCount,
  });

  factory PasswordModel.fromJson(Map<String, dynamic> json) {
    return PasswordModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      username: json['username'] as String? ?? '',
      encryptedPassword: json['encryptedPassword'] as String? ?? '',
      category: json['category'] as String?,
      iconName: json['iconName'] as String?,
      url: json['url'] as String?,
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(
        json['createdAt'] as String? ?? DateTime.now().toIso8601String(),
      ),
      updatedAt: DateTime.parse(
        json['updatedAt'] as String? ?? DateTime.now().toIso8601String(),
      ),
      usageCount: json['usageCount'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'username': username,
      'encryptedPassword': encryptedPassword,
      'category': category,
      'iconName': iconName,
      'url': url,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'usageCount': usageCount,
    };
  }

  PasswordEntity toEntity() => this;

  factory PasswordModel.fromEntity(PasswordEntity entity) {
    return PasswordModel(
      id: entity.id,
      title: entity.title,
      username: entity.username,
      encryptedPassword: entity.encryptedPassword,
      category: entity.category,
      iconName: entity.iconName,
      url: entity.url,
      notes: entity.notes,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      usageCount: entity.usageCount,
    );
  }
}

