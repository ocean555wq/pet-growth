import 'package:intl/intl.dart';

/// 契约 §1.6：时间统一 `yyyy-MM-dd HH:mm:ss`，日期统一 `yyyy-MM-dd`。
/// 禁止使用 `DateTime.parse`（按 ISO8601 解析会失败）。
final DateFormat _dateTimeFormat = DateFormat('yyyy-MM-dd HH:mm:ss');
final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');

DateTime parseDateTime(dynamic value) =>
    _dateTimeFormat.parse(value as String);

DateTime? parseDateTimeOrNull(dynamic value) =>
    value == null ? null : parseDateTime(value);

String formatDateTime(DateTime value) => _dateTimeFormat.format(value);

DateTime parseDate(dynamic value) => _dateFormat.parse(value as String);

DateTime? parseDateOrNull(dynamic value) =>
    value == null ? null : parseDate(value);

String formatDate(DateTime value) => _dateFormat.format(value);

String? formatDateTimeOrNull(DateTime? value) =>
    value == null ? null : _dateTimeFormat.format(value);

String? formatDateOrNull(DateTime? value) =>
    value == null ? null : _dateFormat.format(value);
