import 'package:freezed_annotation/freezed_annotation.dart';

import 'alert.dart';

part 'alert_record.freezed.dart';

/// An alert that cleared, kept in the history of this session.
@freezed
abstract class AlertRecord with _$AlertRecord {
  const factory AlertRecord({
    required Alert alert,
    required DateTime resolvedAt,
  }) = _AlertRecord;
}
