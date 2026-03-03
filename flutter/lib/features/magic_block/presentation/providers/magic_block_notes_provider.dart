import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/magic_block_note_repository_impl.dart';
import '../../domain/entities/magic_block_note.dart';

final magicBlockNotesProvider =
    AsyncNotifierProvider<MagicBlockNotesNotifier, List<MagicBlockNote>>(
  MagicBlockNotesNotifier.new,
);

class MagicBlockNotesNotifier extends AsyncNotifier<List<MagicBlockNote>> {
  @override
  Future<List<MagicBlockNote>> build() async {
    final repo = ref.watch(magicBlockNoteRepositoryProvider);
    final result = await repo.getNotes();
    return result.fold(
      (failure) => throw Exception(failure.toUserMessage()),
      (notes) => notes,
    );
  }

  Future<bool> createNote(String text) async {
    final repo = ref.read(magicBlockNoteRepositoryProvider);
    final result = await repo.createNote(text);

    return result.fold(
      (failure) => false,
      (note) {
        state = AsyncData([note, ...?state.value]);
        return true;
      },
    );
  }

  Future<void> deleteNote(String id) async {
    final repo = ref.read(magicBlockNoteRepositoryProvider);
    final result = await repo.deleteNote(id);

    result.fold(
      (_) {},
      (_) {
        state = AsyncData(
          state.value?.where((n) => n.id != id).toList() ?? [],
        );
      },
    );
  }
}
