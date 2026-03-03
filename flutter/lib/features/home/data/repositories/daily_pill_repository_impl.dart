import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/network/api_exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/daily_pill.dart';
import '../../domain/repositories/daily_pill_repository.dart';
import '../datasources/daily_pill_remote_datasource.dart';

class DailyPillRepositoryImpl implements DailyPillRepository {
  const DailyPillRepositoryImpl(this._dataSource);

  final DailyPillRemoteDataSource _dataSource;

  @override
  AsyncEither<DailyPill> getRandomPill() async {
    try {
      final model = await _dataSource.getRandomPill();
      return Right(model.toEntity());
    } on AppException catch (e) {
      return Left(e.toFailure());
    } on DioException {
      return const Left(NetworkFailure());
    }
  }
}

final _dailyPillDataSourceProvider = Provider<DailyPillRemoteDataSource>(
  (ref) => DailyPillRemoteDataSource(ref.watch(dioClientProvider)),
);

final dailyPillRepositoryProvider = Provider<DailyPillRepository>((ref) {
  return DailyPillRepositoryImpl(ref.watch(_dailyPillDataSourceProvider));
});

final dailyPillProvider = FutureProvider<DailyPill?>((ref) async {
  final result = await ref.watch(dailyPillRepositoryProvider).getRandomPill();
  return result.fold((_) => null, (pill) => pill);
});
