import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failure.dart';
import '../entities/audit_entity.dart';

abstract class AuditRepository {
  Future<Either<Failure, List<AuditEntity>>> getItems();
  // Future<Either<Failure, AuditEntity>> getItemById(String id);
}
