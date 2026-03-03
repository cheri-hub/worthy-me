import '../../../../core/errors/failure.dart';
import '../entities/psyche_record.dart';

abstract class PsycheRecordRepository {
  AsyncEither<PsycheRecord> createRecord(PsycheState state);
  AsyncEither<List<PsycheRecord>> getRecentRecords();
}
