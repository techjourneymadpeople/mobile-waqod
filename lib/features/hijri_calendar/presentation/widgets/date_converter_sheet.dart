import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:waqod/app/theme/app_radius.dart';
import 'package:waqod/app/theme/app_spacing.dart';
import 'package:waqod/core/errors/app_exception.dart';
import 'package:waqod/features/hijri_calendar/presentation/providers/calendar_providers.dart';

/// Modal bottom sheet for converting dates between Gregorian and Hijri calendars.
class DateConverterSheet extends ConsumerStatefulWidget {
  const DateConverterSheet({super.key});

  @override
  ConsumerState<DateConverterSheet> createState() => _DateConverterSheetState();
}

class _DateConverterSheetState extends ConsumerState<DateConverterSheet> {
  bool _gregorianToHijri = true;
  DateTime _selectedGregorian = DateTime.now();
  int _hijriYear = 1448;
  int _hijriMonth = 6;
  int _hijriDay = 1;

  static const _hijriMonths = [
    'Muharram',
    'Safar',
    'Rabiulawal',
    'Rabiulakhir',
    'Jumadilawal',
    'Jumadilakhir',
    'Rajab',
    'Sya\'ban',
    'Ramadan',
    'Syawal',
    'Dzulqaidah',
    'Dzulhijjah',
  ];

  @override
  Widget build(BuildContext context) {
    final conversionAsync = ref.watch(dateConversionProvider);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Konversi Tanggal', style: textTheme.titleLarge),
            const SizedBox(height: AppSpacing.s12),
            Wrap(
              spacing: AppSpacing.s8,
              runSpacing: AppSpacing.s8,
              children: [
                ChoiceChip(
                  label: const Text('Masehi → Hijriah'),
                  selected: _gregorianToHijri,
                  onSelected: (_) => setState(() => _gregorianToHijri = true),
                ),
                ChoiceChip(
                  label: const Text('Hijriah → Masehi'),
                  selected: !_gregorianToHijri,
                  onSelected: (_) => setState(() => _gregorianToHijri = false),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s16),
            if (_gregorianToHijri) ...[
              OutlinedButton.icon(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _selectedGregorian,
                    firstDate: DateTime(1920),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) {
                    setState(() => _selectedGregorian = picked);
                  }
                },
                icon: const Icon(Icons.calendar_today_outlined),
                label: Text(
                  'Tanggal Masehi: ${_selectedGregorian.day}/${_selectedGregorian.month}/${_selectedGregorian.year}',
                ),
              ),
              const SizedBox(height: AppSpacing.s12),
              FilledButton(
                onPressed: () => ref
                    .read(dateConversionProvider.notifier)
                    .convertGregorianToHijri(_selectedGregorian),
                child: const Text('Konversi ke Hijriah'),
              ),
            ] else ...[
              Wrap(
                spacing: AppSpacing.s8,
                runSpacing: AppSpacing.s8,
                children: [
                  DropdownButton<int>(
                    value: _hijriDay,
                    items: [
                      for (var d = 1; d <= 30; d++)
                        DropdownMenuItem(value: d, child: Text('Tgl $d')),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _hijriDay = v);
                    },
                  ),
                  DropdownButton<int>(
                    value: _hijriMonth,
                    items: [
                      for (var m = 1; m <= 12; m++)
                        DropdownMenuItem(
                          value: m,
                          child: Text(_hijriMonths[m - 1]),
                        ),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _hijriMonth = v);
                    },
                  ),
                  DropdownButton<int>(
                    value: _hijriYear,
                    items: [
                      for (var y = 1440; y <= 1460; y++)
                        DropdownMenuItem(value: y, child: Text('$y H')),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _hijriYear = v);
                    },
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s12),
              FilledButton(
                onPressed: () => ref
                    .read(dateConversionProvider.notifier)
                    .convertHijriToGregorian(
                      year: _hijriYear,
                      month: _hijriMonth,
                      day: _hijriDay,
                    ),
                child: const Text('Konversi ke Masehi'),
              ),
            ],
            const SizedBox(height: AppSpacing.s16),
            conversionAsync.when(
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.s12),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (error, _) {
                final message = error is AppException
                    ? error.message
                    : 'Gagal mengonversi tanggal.';
                return Text(
                  message,
                  style: textTheme.bodyMedium?.copyWith(color: colorScheme.error),
                );
              },
              data: (info) {
                if (info == null) return const SizedBox.shrink();
                return Container(
                  padding: const EdgeInsets.all(AppSpacing.s16),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: AppRadius.mediumBorder,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        info.hijriFormatted,
                        style: textTheme.titleMedium?.copyWith(
                          color: colorScheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      Text(
                        info.gregorianFormatted,
                        style: textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
