import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../models/week_anchor_model.dart';

abstract class WeekAnchorRemoteDataSource {
  Future<List<WeekAnchorModel>> getCurrentWeekAnchors();
  Future<WeekAnchorModel> promoteNote(String noteId, String desireOrigin);
  Future<void> deleteAnchor(String id);
}

class WeekAnchorRemoteDataSourceImpl implements WeekAnchorRemoteDataSource {
  const WeekAnchorRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<WeekAnchorModel>> getCurrentWeekAnchors() async {
    final response = await _dio.get<Map<String, dynamic>>('/week_anchors');
    final data = response.data!['data'] as List<dynamic>;
    return data
        .map((json) => WeekAnchorModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<WeekAnchorModel> promoteNote(
      String noteId, String desireOrigin) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/week_anchors/promote_note',
      data: {
        'promotion': {
          'note_id': noteId,
          'desire_origin': desireOrigin,
        }
      },
    );
    return WeekAnchorModel.fromJson(
      response.data!['data'] as Map<String, dynamic>,
    );
  }

  @override
  Future<void> deleteAnchor(String id) async {
    await _dio.delete('/week_anchors/$id');
  }
}

final weekAnchorDataSourceProvider =
    Provider<WeekAnchorRemoteDataSource>((ref) {
  return WeekAnchorRemoteDataSourceImpl(ref.watch(dioClientProvider));
});
