import '../../../../core/network/api_client.dart';
import '../../../../core/error/exception.dart';
import '../models/generator_model.dart';
// import 'package:dio/dio.dart'; // Uncomment if needed

abstract class GeneratorRemoteDataSource {
  Future<List<GeneratorModel>> getItems();
  Future<GeneratorModel> getItemById(String id);
}

class GeneratorRemoteDataSourceImpl implements GeneratorRemoteDataSource {
  final ApiClient apiClient;

  GeneratorRemoteDataSourceImpl(this.apiClient);

  @override
  Future<List<GeneratorModel>> getItems() async {
    try {
      // Example call
      // final response = await apiClient.get('/generator');
      // final List<dynamic> data = response.data as List<dynamic>;
      // return data.map((json) => ${featureClass}Model.fromJson(json as Map<String, dynamic>)).toList();

      // Mock data
      await Future.delayed(const Duration(seconds: 1));
      return [
        const GeneratorModel(id: '1', name: 'Item 1'),
        const GeneratorModel(id: '2', name: 'Item 2'),
      ];
    } catch (e) {
      throw ServerException('Failed to fetch items: $e');
    }
  }

  @override
  Future<GeneratorModel> getItemById(String id) async {
    try {
      // Example call
      // final response = await apiClient.get('/$feature/$id');
      // return ${featureClass}Model.fromJson(response.data as Map<String, dynamic>);

      // Mock data
      await Future.delayed(const Duration(milliseconds: 500));
      return GeneratorModel(id: id, name: 'Sample Item $id');
    } catch (e) {
      throw ServerException('Failed to fetch item: $e');
    }
  }
}
