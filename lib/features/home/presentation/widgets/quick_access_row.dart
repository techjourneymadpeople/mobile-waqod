import 'package:flutter/material.dart';
import 'package:waqod/app/theme/app_spacing.dart';

/// Quick access shortcuts to the primary Waqod features.
class QuickAccessRow extends StatelessWidget {
  const QuickAccessRow({
    super.key,
    required this.onOpenQuran,
    required this.onOpenPrayer,
    required this.onOpenHadith,
    required this.onOpenCalendar,
  });

  final VoidCallback onOpenQuran;
  final VoidCallback onOpenPrayer;
  final VoidCallback onOpenHadith;
  final VoidCallback onOpenCalendar;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.s8,
      runSpacing: AppSpacing.s8,
      children: [
        OutlinedButton.icon(
          onPressed: onOpenQuran,
          icon: const Icon(Icons.menu_book_outlined),
          label: const Text("Qur'an"),
        ),
        OutlinedButton.icon(
          onPressed: onOpenPrayer,
          icon: const Icon(Icons.schedule_outlined),
          label: const Text('Salat'),
        ),
        OutlinedButton.icon(
          onPressed: onOpenHadith,
          icon: const Icon(Icons.format_quote_outlined),
          label: const Text('Hadis'),
        ),
        OutlinedButton.icon(
          onPressed: onOpenCalendar,
          icon: const Icon(Icons.calendar_month_outlined),
          label: const Text('Kalender'),
        ),
      ],
    );
  }
}
