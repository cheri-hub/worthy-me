import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/magic_block_note.dart';

part 'magic_block_note_model.freezed.dart';
part 'magic_block_note_model.g.dart';

@freezed
abstract class MagicBlockNoteModel with _$MagicBlockNoteModel {
  const factory MagicBlockNoteModel({
    required String id,
    required String text,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'promoted_at') DateTime? promotedAt,
  }) = _MagicBlockNoteModel;

  const MagicBlockNoteModel._();

  factory MagicBlockNoteModel.fromJson(Map<String, dynamic> json) =>
      _$MagicBlockNoteModelFromJson(json);

  MagicBlockNote toEntity() => MagicBlockNote(
        id: id,
        text: text,
        createdAt: createdAt,
        promotedAt: promotedAt,
      );
}
