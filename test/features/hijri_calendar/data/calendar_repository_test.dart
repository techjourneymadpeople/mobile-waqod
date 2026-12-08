import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:waqod/core/network/api_result.dart';
import 'package:waqod/features/hijri_calendar/data/datasources/calendar_remote_datasource.dart';
import 'package:waqod/features/hijri_calendar/data/models/calendar_api_models.dart';
import 'package:waqod/features/hijri_calendar/data/repositories/calendar_repository_impl.dart';
import 'package:waqod/features/hijri_calendar/domain/entities/calendar_date_info.dart';

class _MockCalendarRemoteDataSource extends Mock
    implements CalendarRemoteDataSource {}

void main() {
  group('Calendar API Models & Events', () {
    test('CalendarConversionResponseModel parses ce and hijr data', () {
      final model = CalendarConversionResponseModel.fromJson({
        'status': true,
        'data': {
          'method': 'standar',
          'ce': {
            'today': 'Selasa, 8 Desember 2026',
            'day': 8,
            'month': 12,
            'year': 2026,
          },
          'hijr': {
            'today': 'Selasa, 29 Jumadilakhir 1448 H',
            'day': 29,
            'month': 6,
            'monthName': 'Jumadilakhir',
            'year': 1448,
          },
        },
      });

      expect(model.info.gregorianDate, DateTime(2026, 12, 8));
      expect(model.info.hijriDay, 29);
      expect(model.info.hijriMonth, 6);
      expect(model.info.hijriMonthName, 'Jumadilakhir');
      expect(model.info.hijriYear, 1448);
    });

    test('IslamicEventReference returns events for Ramadan', () {
      final events = IslamicEventReference.forHijriMonth(9);
      expect(events, hasLength(2));
      expect(events.first.title, 'Awal Ramadan');
    });
  });

  group('CalendarRepositoryImpl Caching', () {
    test('caches gregorianToHijri results by date key', () async {
      final remote = _MockCalendarRemoteDataSource();
      final repo = CalendarRepositoryImpl(remote);
      final info = CalendarDateInfo(
        gregorianDate: DateTime(2026, 12, 1),
        gregorianFormatted: 'Selasa, 1 Desember 2026',
        hijriFormatted: 'Selasa, 22 Jumadilakhir 1448 H',
        hijriDay: 22,
        hijriMonth: 6,
        hijriMonthName: 'Jumadilakhir',
        hijriYear: 1448,
        method: 'standar',
      );

      when(() => remote.fetchGregorianToHijri('2026-12-01'))
          .thenAnswer((_) async => ApiSuccess(info));

      final first = await repo.gregorianToHijri(DateTime(2026, 12, 1));
      final second = await repo.gregorianToHijri(DateTime(2026, 12, 1));

      expect(first, isA<ApiSuccess<CalendarDateInfo>>());
      expect(second, isA<ApiSuccess<CalendarDateInfo>>());
      verify(() => remote.fetchGregorianToHijri('2026-12-01')).called(1);
    });
  });
}
