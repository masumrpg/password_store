import '../../domain/entities/audit_entity.dart';

class AuditModel extends AuditEntity {
  const AuditModel({
    required super.id,
    required super.name,
  });

  factory AuditModel.fromJson(Map<String, dynamic> json) {
    return AuditModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }

  AuditEntity toEntity() {
    return AuditEntity(
      id: id,
      name: name,
    );
  }
}
