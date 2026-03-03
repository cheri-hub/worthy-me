import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/network/api_exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/psyche_record.dart';
import '../../domain/repositories/psyche_record_repository.dart';

class PsycheRecordRemoteDataSource {
  const PsycheRecordRemoteDataSource(this._dio);
  final Dio _dio;

  Future<Map<String, dynamic>> createRecord(String psycheState) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/psyche_records',
      data: {
        'psyche_record': {'psyche_state': psycheState}
      },
    );
    return response.data!;
  }
}

class PsycheRecordRepositoryImpl implements PsycheRecordRepository {
  const PsycheRecordRepositoryImpl(this._dataSource);
  final PsycheRecordRemoteDataSource _dataSource;

  @override
  AsyncEither<PsycheRecord> createRecord(PsycheState state) async {
    try {
      final data = await _dataSource.createRecord(state.apiValue);
      final recordData = data['data'] as Map<String, dynamic>;
      final microAction = data['micro_action'] as String?;

      final record = PsycheRecord(
        id: recordData['id'] as String,
        psycheState: state,
        recordedAt: DateTime.parse(recordData['recorded_at'] as String),
        microAction: microAction,
      );
      return Right(record);
    } on AppException catch (e) {
      return Left(_toFailure(e));
    } on DioException {
      return const Left(NetworkFailure());
    }
  }

  @override
  AsyncEither<List<PsycheRecord>> getRecentRecords() async {
    return const Right([]);
  }

  Failure _toFailure(AppException e) => e.toFailure();
}

final psycheRecordRepositoryProvider = Provider<PsycheRecordRepository>((ref) {
  return PsycheRecordRepositoryImpl(
    PsycheRecordRemoteDataSource(ref.watch(dioClientProvider)),
  );
});

final psycheRecordProvider =
    AsyncNotifierProvider<PsycheRecordNotifier, PsycheRecord?>(
  PsycheRecordNotifier.new,
);

class PsycheRecordNotifier extends AsyncNotifier<PsycheRecord?> {
  @override
  Future<PsycheRecord?> build() async => null;

  Future<PsycheRecord?> createRecord(PsycheState psycheState) async {
    state = const AsyncLoading();
    final repo = ref.read(psycheRecordRepositoryProvider);
    final result = await repo.createRecord(psycheState);

    return result.fold(
      (failure) {
        state = AsyncError(failure, StackTrace.current);
        return null;
      },
      (record) {
        state = AsyncData(record);
        return record;
      },
    );
  }
}
