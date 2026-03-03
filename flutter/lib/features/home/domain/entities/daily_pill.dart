import 'package:freezed_annotation/freezed_annotation.dart';

part 'daily_pill.freezed.dart';

@freezed
abstract class DailyPill with _$DailyPill {
  const factory DailyPill({
    required String id,
    required String content,
    required String author,
  }) = _DailyPill;
}
