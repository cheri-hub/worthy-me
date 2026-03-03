import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/week_anchor_repository_impl.dart';
import '../../domain/entities/week_anchor.dart';

final weekAnchorsProvider =
    AsyncNotifierProvider<WeekAnchorsNotifier, List<WeekAnchor>>(
  WeekAnchorsNotifier.new,
);

class WeekAnchorsNotifier extends AsyncNotifier<List<WeekAnchor>> {
  @override
  Future<List<WeekAnchor>> build() async {
    final repo = ref.watch(weekAnchorRepositoryProvider);
    final result = await repo.getCurrentWeekAnchors();
    return result.fold(
      (failure) => throw Exception(failure.toUserMessage()),
      (anchors) => anchors,
    );
  }

  Future<bool> promoteNote(String noteId, DesireOrigin desireOrigin) async {
    final repo = ref.read(weekAnchorRepositoryProvider);
    final result = await repo.promoteNote(noteId, desireOrigin);

    return result.fold(
      (failure) => false,
      (anchor) {
        state = AsyncData([...?state.value, anchor]);
        return true;
      },
    );
  }

  Future<void> deleteAnchor(String id) async {
    final repo = ref.read(weekAnchorRepositoryProvider);
    final result = await repo.deleteAnchor(id);

    result.fold(
      (_) {},
      (_) {
        state = AsyncData(
          state.value?.where((a) => a.id != id).toList() ?? [],
        );
      },
    );
  }
}
