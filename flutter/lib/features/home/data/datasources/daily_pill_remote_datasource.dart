import 'package:dio/dio.dart';
import '../../../../core/network/api_exceptions.dart';
import '../models/daily_pill_model.dart';

class DailyPillRemoteDataSource {
  const DailyPillRemoteDataSource(this._dio);

  final Dio _dio;

  Future<DailyPillModel> getRandomPill() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/v1/daily_pills/random',
      );
      return DailyPillModel.fromJson(
          response.data!['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw e.toAppException();
    }
  }
}
