import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:waqod/app/theme/app_colors.dart';
import 'package:waqod/app/theme/app_radius.dart';
import 'package:waqod/app/theme/app_spacing.dart';
import 'package:waqod/core/errors/app_exception.dart';
import 'package:waqod/features/hijri_calendar/domain/entities/calendar_date_info.dart';
import 'package:waqod/features/hijri_calendar/presentation/providers/calendar_providers.dart';
import 'package:waqod/features/hijri_calendar/presentation/widgets/date_converter_sheet.dart';
import 'package:waqod/shared/widgets/waqod_state_view.dart';
import 'package:waqod/shared/widgets/waqod_surface_card.dart';

/// Hijri Calendar tab displaying monthly Hijri/Gregorian grid, month navigation,
/// selected day details, date conversion, and Hijri milestone references.
class HijriCalendarPage extends ConsumerWidget {
  const HijriCalendarPage({super.key});

  static const _monthNames = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static const _weekdayHeaders = [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final monthStart = ref.watch(selectedCalendarMonthProvider);
    final selectedDay = ref.watch(selectedCalendarDayProvider);
    final anchorAsync = ref.watch(monthAnchorProvider);
    final selectedInfoAsync = ref.watch(selectedDayInfoProvider);

    return anchorAsync.when(
      loading: () =>
          const WaqodLoadingView(message: 'Memuat kalender Hijriah...'),
      error: (error, _) {
        if (error is NetworkException &&
            error.type == NetworkErrorType.connection) {
          return WaqodOfflineView(
            onRetry: () => ref.invalidate(monthAnchorProvider),
          );
        }
        final message = error is AppException
            ? error.message
            : 'Gagal memuat kalender Hijriah.';
        return WaqodErrorView(
          message: message,
          onRetry: () => ref.invalidate(monthAnchorProvider),
        );
      },
      data: (anchor) {
        final textTheme = Theme.of(context).textTheme;
        final colorScheme = Theme.of(context).colorScheme;
        final semantic = context.semanticColors;

        final daysInMonth =
            DateTime(monthStart.year, monthStart.month + 1, 0).day;
        final leadingEmptyCells = monthStart.weekday - 1;
        final now = DateTime.now();
        final events = IslamicEventReference.forHijriMonth(anchor.hijriMonth);

        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(monthAnchorProvider);
            ref.invalidate(selectedDayInfoProvider);
          },
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.s16),
                children: [
                  WaqodSurfaceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            IconButton(
                              onPressed: () => ref
                                  .read(selectedCalendarMonthProvider.notifier)
                                  .previousMonth(),
                              tooltip: 'Bulan Sebelumnya',
                              icon: const Icon(Icons.chevron_left_rounded),
                            ),
                            Expanded(
                              child: Column(
                                children: [
                                  Text(
                                    '${_monthNames[monthStart.month - 1]} ${monthStart.year}',
                                    style: textTheme.titleMedium,
                                    textAlign: TextAlign.center,
                                  ),
                                  Text(
                                    '${anchor.hijriMonthName} ${anchor.hijriYear} H',
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: colorScheme.primary,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => ref
                                  .read(selectedCalendarMonthProvider.notifier)
                                  .nextMonth(),
                              tooltip: 'Bulan Berikutnya',
                              icon: const Icon(Icons.chevron_right_rounded),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.s8),
                        Wrap(
                          spacing: AppSpacing.s8,
                          runSpacing: AppSpacing.s8,
                          alignment: WrapAlignment.center,
                          children: [
                            OutlinedButton(
                              onPressed: () {
                                ref
                                    .read(
                                      selectedCalendarMonthProvider.notifier,
                                    )
                                    .goToToday();
                                ref
                                    .read(selectedCalendarDayProvider.notifier)
                                    .selectDay(now);
                              },
                              child: const Text('Hari Ini'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () {
                                showModalBottomSheet<void>(
                                  context: context,
                                  isScrollControlled: true,
                                  builder: (_) => const DateConverterSheet(),
                                );
                              },
                              icon: const Icon(Icons.swap_horiz_rounded),
                              label: const Text('Konversi Tanggal'),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.s16),
                        Row(
                          children: [
                            for (final header in _weekdayHeaders)
                              Expanded(
                                child: Text(
                                  header,
                                  textAlign: TextAlign.center,
                                  style: textTheme.labelMedium,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.s8),
                        _CalendarMonthGrid(
                          monthStart: monthStart,
                          daysInMonth: daysInMonth,
                          leadingEmptyCells: leadingEmptyCells,
                          selectedDay: selectedDay,
                          now: now,
                          anchor: anchor,
                          onSelectDay: (day) => ref
                              .read(selectedCalendarDayProvider.notifier)
                              .selectDay(day),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  WaqodSurfaceCard(
                    child: selectedInfoAsync.when(
                      loading: () => const Padding(
                        padding: EdgeInsets.all(AppSpacing.s8),
                        child: LinearProgressIndicator(),
                      ),
                      error: (_, __) => Text(
                        'Pilih tanggal lain atau coba segarkan untuk detail Hijriah.',
                        style: textTheme.bodyMedium,
                      ),
                      data: (info) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Tanggal Terpilih', style: textTheme.labelMedium),
                          const SizedBox(height: AppSpacing.s4),
                          Text(info.hijriFormatted, style: textTheme.titleMedium),
                          const SizedBox(height: AppSpacing.s4),
                          Text(
                            info.gregorianFormatted,
                            style: textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  WaqodSurfaceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Referensi Hari Penting (${anchor.hijriMonthName})',
                          style: textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.s8),
                        if (events.isEmpty)
                          Text(
                            'Tidak ada hari besar Hijriah tetap pada bulan ini.',
                            style: textTheme.bodyMedium,
                          )
                        else
                          for (final event in events)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: AppSpacing.s4,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.star_outline_rounded,
                                    size: 18,
                                    color: semantic.accentGold,
                                  ),
                                  const SizedBox(width: AppSpacing.s8),
                                  Expanded(
                                    child: Text(
                                      '${event.hijriDay} ${anchor.hijriMonthName} — ${event.title}',
                                      style: textTheme.bodyMedium,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Estimates the Hijri day-of-month for grid cells anchored on day 1 of the month.
  static int _estimateHijriDay({
    required CalendarDateInfo anchor,
    required int dayOffset,
  }) {
    final monthLength = anchor.hijriMonth.isOdd ? 30 : 29;
    final raw = anchor.hijriDay + dayOffset;
    if (raw <= monthLength) return raw;
    final nextMonthLen = (anchor.hijriMonth + 1).isOdd ? 30 : 29;
    final overflow = raw - monthLength;
    return overflow <= nextMonthLen ? overflow : overflow - nextMonthLen;
  }
}

class _CalendarMonthGrid extends StatelessWidget {
  const _CalendarMonthGrid({
    required this.monthStart,
    required this.daysInMonth,
    required this.leadingEmptyCells,
    required this.selectedDay,
    required this.now,
    required this.anchor,
    required this.onSelectDay,
  });

  final DateTime monthStart;
  final int daysInMonth;
  final int leadingEmptyCells;
  final DateTime selectedDay;
  final DateTime now;
  final CalendarDateInfo anchor;
  final ValueChanged<DateTime> onSelectDay;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final semantic = context.semanticColors;

    final totalCells = leadingEmptyCells + daysInMonth;
    final rowCount = (totalCells / 7).ceil();

    return Column(
      children: [
        for (var row = 0; row < rowCount; row++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.s4),
            child: Row(
              children: [
                for (var col = 0; col < 7; col++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: _buildCell(
                        context,
                        cellIndex: row * 7 + col,
                        colorScheme: colorScheme,
                        textTheme: textTheme,
                        semantic: semantic,
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildCell(
    BuildContext context, {
    required int cellIndex,
    required ColorScheme colorScheme,
    required TextTheme textTheme,
    required WaqodSemanticColors semantic,
  }) {
    if (cellIndex < leadingEmptyCells ||
        cellIndex >= leadingEmptyCells + daysInMonth) {
      return const SizedBox(height: AppSpacing.minTouchTarget);
    }

    final dayNumber = cellIndex - leadingEmptyCells + 1;
    final cellDate = DateTime(monthStart.year, monthStart.month, dayNumber);
    final isToday = cellDate.year == now.year &&
        cellDate.month == now.month &&
        cellDate.day == now.day;
    final isSelected = cellDate.year == selectedDay.year &&
        cellDate.month == selectedDay.month &&
        cellDate.day == selectedDay.day;

    final estHijriDay = HijriCalendarPage._estimateHijriDay(
      anchor: anchor,
      dayOffset: dayNumber - 1,
    );

    return InkWell(
      borderRadius: AppRadius.smallBorder,
      onTap: () => onSelectDay(cellDate),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppSpacing.minTouchTarget,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.s4),
          decoration: BoxDecoration(
            color: isSelected
                ? colorScheme.primaryContainer
                : isToday
                    ? colorScheme.surfaceContainerHighest
                    : null,
            border: isToday ? Border.all(color: colorScheme.primary) : null,
            borderRadius: AppRadius.smallBorder,
          ),
          alignment: Alignment.center,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$dayNumber',
                style: textTheme.labelLarge?.copyWith(
                  color: isSelected ? colorScheme.onPrimaryContainer : null,
                ),
              ),
              Text(
                '$estHijriDay',
                style: textTheme.labelMedium?.copyWith(
                  fontSize: 10,
                  color: isSelected
                      ? colorScheme.onPrimaryContainer
                      : semantic.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
