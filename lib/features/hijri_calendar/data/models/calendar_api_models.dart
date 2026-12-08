import 'package:waqod/features/hijri_calendar/domain/entities/calendar_date_info.dart';

/// Typed response parser for `/cal/today`, `/cal/hijr/{date}`, and `/cal/ce/{date}`.
class CalendarConversionResponseModel {
  const CalendarConversionResponseModel({required this.info});

  final CalendarDateInfo info;

  factory CalendarConversionResponseModel.fromJson(Map<String, dynamic> json) {
    if (json['status'] != true) {
      throw const FormatException('API status was false for calendar');
    }
    final data = json['data'];
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Missing data object in calendar response');
    }

    final ce = data['ce'] as Map<String, dynamic>?;
    final hijr = data['hijr'] as Map<String, dynamic>?;
    if (ce == null || hijr == null) {
      throw const FormatException('Missing ce or hijr fields in calendar');
    }

    final ceYear = (ce['year'] as num?)?.toInt();
    final ceMonth = (ce['month'] as num?)?.toInt();
    final ceDay = (ce['day'] as num?)?.toInt();
    final hijrYear = (hijr['year'] as num?)?.toInt();
    final hijrMonth = (hijr['month'] as num?)?.toInt();
    final hijrDay = (hijr['day'] as num?)?.toInt();

    if (ceYear == null ||
        ceMonth == null ||
        ceDay == null ||
        hijrYear == null ||
        hijrMonth == null ||
        hijrDay == null) {
      throw const FormatException('Missing numeric date parts in calendar');
    }

    return CalendarConversionResponseModel(
      info: CalendarDateInfo(
        gregorianDate: DateTime(ceYear, ceMonth, ceDay),
        gregorianFormatted: (ce['today'] as String?) ?? '',
        hijriFormatted: (hijr['today'] as String?) ?? '',
        hijriDay: hijrDay,
        hijriMonth: hijrMonth,
        hijriMonthName: (hijr['monthName'] as String?) ?? '',
        hijriYear: hijrYear,
        method: (data['method'] as String?) ?? 'standar',
      ),
    );
  }
}
