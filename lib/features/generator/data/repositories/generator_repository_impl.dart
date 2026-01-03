import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/exception.dart';
import '../../domain/repositories/generator_repository.dart';
import '../../domain/entities/generator_entity.dart';
import '../datasources/generator_remote_datasource.dart';

class GeneratorRepositoryImpl implements GeneratorRepository {
  final GeneratorRemoteDataSource remoteDataSource;

  GeneratorRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, List<GeneratorEntity>>> getItems() async {
    try {
      final models = await remoteDataSource.getItems();
      return Right(models.map((e) => e.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
