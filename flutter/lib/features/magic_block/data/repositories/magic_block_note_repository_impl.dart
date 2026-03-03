import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/network/api_exceptions.dart';
import '../../domain/entities/magic_block_note.dart';
import '../../domain/repositories/magic_block_note_repository.dart';
import '../datasources/magic_block_note_remote_datasource.dart';

class MagicBlockNoteRepositoryImpl implements MagicBlockNoteRepository {
  const MagicBlockNoteRepositoryImpl(this._dataSource);

  final MagicBlockNoteRemoteDataSource _dataSource;

  @override
  AsyncEither<List<MagicBlockNote>> getNotes() async {
    try {
      final models = await _dataSource.getNotes();
      return Right(models.map((m) => m.toEntity()).toList());
    } on AppException catch (e) {
      return Left(_toFailure(e));
    } on DioException {
      return const Left(NetworkFailure());
    }
  }

  @override
  AsyncEither<MagicBlockNote> createNote(String text) async {
    try {
      final model = await _dataSource.createNote(text);
      return Right(model.toEntity());
    } on AppException catch (e) {
      return Left(_toFailure(e));
    } on DioException {
      return const Left(NetworkFailure());
    }
  }

  @override
  AsyncEither<void> deleteNote(String id) async {
    try {
      await _dataSource.deleteNote(id);
      return const Right(null);
    } on AppException catch (e) {
      return Left(_toFailure(e));
    } on DioException {
      return const Left(NetworkFailure());
    }
  }

  Failure _toFailure(AppException e) => e.toFailure();
}

final magicBlockNoteRepositoryProvider =
    Provider<MagicBlockNoteRepository>((ref) {
  return MagicBlockNoteRepositoryImpl(
    ref.watch(magicBlockNoteDataSourceProvider),
  );
});
