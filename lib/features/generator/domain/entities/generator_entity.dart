import 'package:equatable/equatable.dart';

class GeneratorEntity extends Equatable {
  final String id;
  final String name;

  const GeneratorEntity({
    required this.id,
    required this.name,
  });

  @override
  List<Object?> get props => [id, name];
}
