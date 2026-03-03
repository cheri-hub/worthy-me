import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/network/api_exceptions.dart';
import '../../domain/entities/week_anchor.dart';
import '../../domain/repositories/week_anchor_repository.dart';
import '../datasources/week_anchor_remote_datasource.dart';

class WeekAnchorRepositoryImpl implements WeekAnchorRepository {
  const WeekAnchorRepositoryImpl(this._dataSource);

  final WeekAnchorRemoteDataSource _dataSource;

  @override
  AsyncEither<List<WeekAnchor>> getCurrentWeekAnchors() async {
    try {
      final models = await _dataSource.getCurrentWeekAnchors();
      return Right(models.map((m) => m.toEntity()).toList());
    } on AppException catch (e) {
      return Left(_toFailure(e));
    } on DioException {
      return const Left(NetworkFailure());
    }
  }

  @override
  AsyncEither<WeekAnchor> promoteNote(
      String noteId, DesireOrigin desireOrigin) async {
    try {
      final model = await _dataSource.promoteNote(
        noteId,
        desireOrigin == DesireOrigin.internal ? 'internal' : 'external',
      );
      return Right(model.toEntity());
    } on AppException catch (e) {
      return Left(_toFailure(e));
    } on DioException {
      return const Left(NetworkFailure());
    }
  }

  @override
  AsyncEither<void> deleteAnchor(String id) async {
    try {
      await _dataSource.deleteAnchor(id);
      return const Right(null);
    } on AppException catch (e) {
      return Left(_toFailure(e));
    } on DioException {
      return const Left(NetworkFailure());
    }
  }

  Failure _toFailure(AppException e) => e.toFailure();
}

final weekAnchorRepositoryProvider = Provider<WeekAnchorRepository>((ref) {
  return WeekAnchorRepositoryImpl(ref.watch(weekAnchorDataSourceProvider));
});
