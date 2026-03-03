import 'package:freezed_annotation/freezed_annotation.dart';

part 'psyche_record.freezed.dart';

enum PsycheState {
  idState,
  egoState,
  superegoState;

  String get emoji => switch (this) {
        PsycheState.idState => '🌪️',
        PsycheState.egoState => '⚓',
        PsycheState.superegoState => '⚖️',
      };

  String get label => switch (this) {
        PsycheState.idState => 'O Impulso (Id)',
        PsycheState.egoState => 'O Centro (Ego)',
        PsycheState.superegoState => 'O Juiz (Superego)',
      };

  String get apiValue => switch (this) {
        PsycheState.idState => 'id_state',
        PsycheState.egoState => 'ego_state',
        PsycheState.superegoState => 'superego_state',
      };
}

@freezed
abstract class PsycheRecord with _$PsycheRecord {
  const factory PsycheRecord({
    required String id,
    required PsycheState psycheState,
    required DateTime recordedAt,
    String? microAction,
  }) = _PsycheRecord;
}
