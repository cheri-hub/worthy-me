import '../../../../core/errors/failure.dart';
import '../entities/week_anchor.dart';

abstract class WeekAnchorRepository {
  AsyncEither<List<WeekAnchor>> getCurrentWeekAnchors();
  AsyncEither<WeekAnchor> promoteNote(String noteId, DesireOrigin desireOrigin);
  AsyncEither<void> deleteAnchor(String id);
}
