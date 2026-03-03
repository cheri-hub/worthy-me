import 'package:freezed_annotation/freezed_annotation.dart';

part 'week_anchor.freezed.dart';

enum DesireOrigin { internal, external }

@freezed
abstract class WeekAnchor with _$WeekAnchor {
  const factory WeekAnchor({
    required String id,
    required String text,
    required DesireOrigin desireOrigin,
    required DateTime promotedAt,
  }) = _WeekAnchor;
}
