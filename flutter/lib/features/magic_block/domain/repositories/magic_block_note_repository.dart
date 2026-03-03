import '../../../../core/errors/failure.dart';
import '../entities/magic_block_note.dart';

abstract class MagicBlockNoteRepository {
  AsyncEither<List<MagicBlockNote>> getNotes();
  AsyncEither<MagicBlockNote> createNote(String text);
  AsyncEither<void> deleteNote(String id);
}
