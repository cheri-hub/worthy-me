import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../models/magic_block_note_model.dart';

abstract class MagicBlockNoteRemoteDataSource {
  Future<List<MagicBlockNoteModel>> getNotes();
  Future<MagicBlockNoteModel> createNote(String text);
  Future<void> deleteNote(String id);
}

class MagicBlockNoteRemoteDataSourceImpl
    implements MagicBlockNoteRemoteDataSource {
  const MagicBlockNoteRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<MagicBlockNoteModel>> getNotes() async {
    final response = await _dio.get<Map<String, dynamic>>('/magic_block_notes');
    final data = response.data!['data'] as List<dynamic>;
    return data
        .map((json) =>
            MagicBlockNoteModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<MagicBlockNoteModel> createNote(String text) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/magic_block_notes',
      data: {
        'note': {'text': text}
      },
    );
    return MagicBlockNoteModel.fromJson(
      response.data!['data'] as Map<String, dynamic>,
    );
  }

  @override
  Future<void> deleteNote(String id) async {
    await _dio.delete('/magic_block_notes/$id');
  }
}

final magicBlockNoteDataSourceProvider =
    Provider<MagicBlockNoteRemoteDataSource>((ref) {
  return MagicBlockNoteRemoteDataSourceImpl(ref.watch(dioClientProvider));
});
