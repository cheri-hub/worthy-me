import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/week_anchor.dart';

part 'week_anchor_model.freezed.dart';
part 'week_anchor_model.g.dart';

@freezed
abstract class WeekAnchorModel with _$WeekAnchorModel {
  const factory WeekAnchorModel({
    required String id,
    required String text,
    @JsonKey(name: 'desire_origin') required String desireOrigin,
    @JsonKey(name: 'promoted_at') required DateTime promotedAt,
  }) = _WeekAnchorModel;

  const WeekAnchorModel._();

  factory WeekAnchorModel.fromJson(Map<String, dynamic> json) =>
      _$WeekAnchorModelFromJson(json);

  WeekAnchor toEntity() => WeekAnchor(
        id: id,
        text: text,
        desireOrigin: desireOrigin == 'internal'
            ? DesireOrigin.internal
            : DesireOrigin.external,
        promotedAt: promotedAt,
      );
}
