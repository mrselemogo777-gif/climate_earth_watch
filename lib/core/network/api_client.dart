import 'package:dio/dio.dart';
import '../config/api_config.dart';

class ApiClient {
  static String get baseUrl => ApiConfig.baseUrl;
  final Dio _dio = Dio(BaseOptions(
    baseUrl: ApiConfig.baseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 30),
  ));

  Future<Map<String, dynamic>> classify({
    required String district,
    required String dekadDate,
  }) async {
    final response = await _dio.post('/predict', data: {
      'district': district,
      'year': int.parse(dekadDate.split('-').first),
      'dekad': dekadDate,
    });
    return response.data as Map<String, dynamic>;
  }

  Future<List<dynamic>> getLatestClassification() async {
    final response = await _dio.get('/forecast/latest');
    final data = response.data as Map<String, dynamic>;
    return data['predictions'] as List<dynamic>;
  }
}
