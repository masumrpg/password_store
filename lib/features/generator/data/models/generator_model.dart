import '../../domain/entities/generator_entity.dart';

class GeneratorModel extends GeneratorEntity {
  const GeneratorModel({
    required super.id,
    required super.name,
  });

  factory GeneratorModel.fromJson(Map<String, dynamic> json) {
    return GeneratorModel(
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

  GeneratorEntity toEntity() {
    return GeneratorEntity(
      id: id,
      name: name,
    );
  }
}
