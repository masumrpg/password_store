import '../../../../core/network/api_client.dart';
import '../../../../core/error/exception.dart';
import '../models/audit_model.dart';
// import 'package:dio/dio.dart'; // Uncomment if needed

abstract class AuditRemoteDataSource {
  Future<List<AuditModel>> getItems();
  Future<AuditModel> getItemById(String id);
}

class AuditRemoteDataSourceImpl implements AuditRemoteDataSource {
  final ApiClient apiClient;

  AuditRemoteDataSourceImpl(this.apiClient);

  @override
  Future<List<AuditModel>> getItems() async {
    try {
      // Example call
      // final response = await apiClient.get('/audit');
      // final List<dynamic> data = response.data as List<dynamic>;
      // return data.map((json) => ${featureClass}Model.fromJson(json as Map<String, dynamic>)).toList();

      // Mock data
      await Future.delayed(const Duration(seconds: 1));
      return [
        const AuditModel(id: '1', name: 'Item 1'),
        const AuditModel(id: '2', name: 'Item 2'),
      ];
    } catch (e) {
      throw ServerException('Failed to fetch items: $e');
    }
  }

  @override
  Future<AuditModel> getItemById(String id) async {
    try {
      // Example call
      // final response = await apiClient.get('/$feature/$id');
      // return ${featureClass}Model.fromJson(response.data as Map<String, dynamic>);

      // Mock data
      await Future.delayed(const Duration(milliseconds: 500));
      return AuditModel(id: id, name: 'Sample Item $id');
    } catch (e) {
      throw ServerException('Failed to fetch item: $e');
    }
  }
}
