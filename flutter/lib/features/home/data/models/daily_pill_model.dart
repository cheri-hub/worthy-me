import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/daily_pill.dart';

part 'daily_pill_model.freezed.dart';
part 'daily_pill_model.g.dart';

@freezed
abstract class DailyPillModel with _$DailyPillModel {
  const DailyPillModel._();

  const factory DailyPillModel({
    required String id,
    required String content,
    required String author,
  }) = _DailyPillModel;

  factory DailyPillModel.fromJson(Map<String, dynamic> json) =>
      _$DailyPillModelFromJson(json);

  DailyPill toEntity() => DailyPill(
        id: id,
        content: content,
        author: author,
      );
}
