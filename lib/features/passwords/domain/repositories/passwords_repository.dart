import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failure.dart';
import '../entities/passwords_entity.dart';

/// Repository interface for password operations.
abstract class PasswordsRepository {
  Future<Either<Failure, List<PasswordEntity>>> getAllPasswords();
  Future<Either<Failure, PasswordEntity>> getPasswordById(String id);
  Future<Either<Failure, void>> savePassword(PasswordEntity password);
  Future<Either<Failure, void>> deletePassword(String id);
  Future<Either<Failure, void>> incrementUsageCount(String id);
}
