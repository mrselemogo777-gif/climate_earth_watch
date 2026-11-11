import 'package:dio/dio.dart';

class ApiClient {
  static const String baseUrl = 'http://10.0.2.2:8000';
  final Dio _dio = Dio(BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 20),
  ));

  Future<Map<String, dynamic>> classify({
    required String district,
    String? dekadDate,
    double threshold = 0.65,
  }) async {
    final response = await _dio.post('/classify', data: {
      'district': district,
      'dekad_date': dekadDate,
      'threshold': threshold,
    });
    return response.data as Map<String, dynamic>;
  }

  Future<List<dynamic>> getDistrictsSummary({String? dekadDate}) async {
    final response = await _dio.get('/districts/summary',
      queryParameters: dekadDate != null ? {'dekad_date': dekadDate} : null);
    return response.data as List<dynamic>;
  }

  Future<Map<String, dynamic>> getAvailableDates() async {
    final response = await _dio.get('/available-dates');
    return response.data as Map<String, dynamic>;
  }
}
