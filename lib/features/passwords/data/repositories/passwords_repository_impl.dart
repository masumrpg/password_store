import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failure.dart';
import '../../domain/repositories/passwords_repository.dart';
import '../../domain/entities/passwords_entity.dart';
import '../datasources/passwords_remote_datasource.dart';
import '../models/passwords_model.dart';

/// Repository implementation for password operations.
class PasswordsRepositoryImpl implements PasswordsRepository {
  final PasswordsLocalDataSource localDataSource;

  PasswordsRepositoryImpl(this.localDataSource);

  @override
  Future<Either<Failure, List<PasswordEntity>>> getAllPasswords() async {
    try {
      final models = await localDataSource.getAllPasswords();
      return Right(models.map((e) => e.toEntity()).toList());
    } catch (e) {
      return Left(CacheFailure('Failed to load passwords: $e'));
    }
  }

  @override
  Future<Either<Failure, PasswordEntity>> getPasswordById(String id) async {
    try {
      final model = await localDataSource.getPasswordById(id);
      if (model != null) {
        return Right(model.toEntity());
      } else {
        return const Left(CacheFailure('Password not found'));
      }
    } catch (e) {
      return Left(CacheFailure('Failed to load password: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> savePassword(PasswordEntity password) async {
    try {
      final model = PasswordModel.fromEntity(password);
      await localDataSource.savePassword(model);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Failed to save password: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> deletePassword(String id) async {
    try {
      await localDataSource.deletePassword(id);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Failed to delete password: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> incrementUsageCount(String id) async {
    try {
      final model = await localDataSource.getPasswordById(id);
      if (model != null) {
        final updated = PasswordModel(
          id: model.id,
          title: model.title,
          username: model.username,
          encryptedPassword: model.encryptedPassword,
          category: model.category,
          iconName: model.iconName,
          createdAt: model.createdAt,
          updatedAt: model.updatedAt,
          usageCount: model.usageCount + 1,
        );
        await localDataSource.updatePassword(updated);
        return const Right(null);
      } else {
        return const Left(CacheFailure('Password not found'));
      }
    } catch (e) {
      return Left(CacheFailure('Failed to update usage count: $e'));
    }
  }
}
