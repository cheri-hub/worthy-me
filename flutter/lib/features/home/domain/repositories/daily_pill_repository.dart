import '../../../../core/errors/failure.dart';
import '../entities/daily_pill.dart';

abstract class DailyPillRepository {
  AsyncEither<DailyPill> getRandomPill();
}
