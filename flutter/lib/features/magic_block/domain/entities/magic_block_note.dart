import 'package:freezed_annotation/freezed_annotation.dart';

part 'magic_block_note.freezed.dart';

@freezed
abstract class MagicBlockNote with _$MagicBlockNote {
  const factory MagicBlockNote({
    required String id,
    required String text,
    required DateTime createdAt,
    DateTime? promotedAt,
  }) = _MagicBlockNote;

  const MagicBlockNote._();

  bool get isPromoted => promotedAt != null;
}
