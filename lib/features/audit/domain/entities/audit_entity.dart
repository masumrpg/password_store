import 'package:equatable/equatable.dart';

class AuditEntity extends Equatable {
  final String id;
  final String name;

  const AuditEntity({
    required this.id,
    required this.name,
  });

  @override
  List<Object?> get props => [id, name];
}
