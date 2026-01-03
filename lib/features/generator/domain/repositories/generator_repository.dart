import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failure.dart';
import '../entities/generator_entity.dart';

abstract class GeneratorRepository {
  Future<Either<Failure, List<GeneratorEntity>>> getItems();
  // Future<Either<Failure, GeneratorEntity>> getItemById(String id);
}
