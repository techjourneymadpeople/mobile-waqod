import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:waqod/core/network/api_result.dart';
import 'package:waqod/core/network/dio_client.dart';
import 'package:waqod/features/hijri_calendar/data/datasources/calendar_remote_datasource.dart';
import 'package:waqod/features/hijri_calendar/data/repositories/calendar_repository_impl.dart';
import 'package:waqod/features/hijri_calendar/domain/entities/calendar_date_info.dart';
import 'package:waqod/features/hijri_calendar/domain/repositories/calendar_repository.dart';

final calendarRemoteDataSourceProvider = Provider<CalendarRemoteDataSource>((ref) {
  return CalendarRemoteDataSource(ref.watch(dioClientProvider));
});

final calendarRepositoryProvider = Provider<CalendarRepository>((ref) {
  return CalendarRepositoryImpl(ref.watch(calendarRemoteDataSourceProvider));
});

class SelectedCalendarMonthNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, 1);
  }

  void previousMonth() {
    state = DateTime(state.year, state.month - 1, 1);
  }

  void nextMonth() {
    state = DateTime(state.year, state.month + 1, 1);
  }

  void goToToday() {
    final now = DateTime.now();
    state = DateTime(now.year, now.month, 1);
  }
}

final selectedCalendarMonthProvider =
    NotifierProvider<SelectedCalendarMonthNotifier, DateTime>(
  SelectedCalendarMonthNotifier.new,
);

class SelectedCalendarDayNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  void selectDay(DateTime day) {
    state = DateTime(day.year, day.month, day.day);
  }
}

final selectedCalendarDayProvider =
    NotifierProvider<SelectedCalendarDayNotifier, DateTime>(
  SelectedCalendarDayNotifier.new,
);

final monthAnchorProvider = FutureProvider<CalendarDateInfo>((ref) async {
  final monthStart = ref.watch(selectedCalendarMonthProvider);
  final result =
      await ref.watch(calendarRepositoryProvider).gregorianToHijri(monthStart);
  return switch (result) {
    ApiSuccess(:final data) => data,
    ApiFailure(:final exception) => throw exception,
  };
});

final selectedDayInfoProvider = FutureProvider<CalendarDateInfo>((ref) async {
  final day = ref.watch(selectedCalendarDayProvider);
  final result =
      await ref.watch(calendarRepositoryProvider).gregorianToHijri(day);
  return switch (result) {
    ApiSuccess(:final data) => data,
    ApiFailure(:final exception) => throw exception,
  };
});

class DateConversionNotifier extends AsyncNotifier<CalendarDateInfo?> {
  @override
  Future<CalendarDateInfo?> build() async => null;

  Future<void> convertGregorianToHijri(DateTime date) async {
    state = const AsyncLoading<CalendarDateInfo?>();
    state = await AsyncValue.guard(() async {
      final result =
          await ref.read(calendarRepositoryProvider).gregorianToHijri(date);
      return switch (result) {
        ApiSuccess(:final data) => data,
        ApiFailure(:final exception) => throw exception,
      };
    });
  }

  Future<void> convertHijriToGregorian({
    required int year,
    required int month,
    required int day,
  }) async {
    state = const AsyncLoading<CalendarDateInfo?>();
    state = await AsyncValue.guard(() async {
      final result =
          await ref.read(calendarRepositoryProvider).hijriToGregorian(
                year: year,
                month: month,
                day: day,
              );
      return switch (result) {
        ApiSuccess(:final data) => data,
        ApiFailure(:final exception) => throw exception,
      };
    });
  }
}

final dateConversionProvider =
    AsyncNotifierProvider<DateConversionNotifier, CalendarDateInfo?>(
  DateConversionNotifier.new,
);
