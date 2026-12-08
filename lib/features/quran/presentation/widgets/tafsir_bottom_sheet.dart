import 'package:flutter/material.dart';
import 'package:waqod/app/theme/app_spacing.dart';
import 'package:waqod/features/quran/domain/entities/quran_reading_state.dart';
import 'package:waqod/features/quran/domain/entities/surah.dart';

/// Modal bottom sheet displaying tafsir for a specific Ayah with source switching.
class TafsirBottomSheet extends StatefulWidget {
  const TafsirBottomSheet({
    super.key,
    required this.surahName,
    required this.ayah,
    required this.initialSource,
  });

  final String surahName;
  final Ayah ayah;
  final TafsirSource initialSource;

  @override
  State<TafsirBottomSheet> createState() => _TafsirBottomSheetState();
}

class _TafsirBottomSheetState extends State<TafsirBottomSheet> {
  late TafsirSource _selectedSource;

  @override
  void initState() {
    super.initState();
    _selectedSource = widget.initialSource;
  }

  String? _resolveText(TafsirSource source) {
    final tafsir = widget.ayah.tafsir;
    return switch (source) {
      TafsirSource.kemenagShort => tafsir.kemenagShort,
      TafsirSource.kemenagLong => tafsir.kemenagLong,
      TafsirSource.quraish => tafsir.quraish,
      TafsirSource.jalalayn => tafsir.jalalayn,
    };
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final content = _resolveText(_selectedSource);

    return SafeArea(
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        builder: (context, scrollController) {
          return ListView(
            controller: scrollController,
            padding: const EdgeInsets.all(AppSpacing.s24),
            children: [
              Text(
                'Tafsir ${widget.surahName} : ${widget.ayah.ayahNumber}',
                style: textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.s12),
              Wrap(
                spacing: AppSpacing.s8,
                runSpacing: AppSpacing.s8,
                children: [
                  for (final source in TafsirSource.values)
                    ChoiceChip(
                      label: Text(source.label),
                      selected: _selectedSource == source,
                      onSelected: (_) => setState(() => _selectedSource = source),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.s16),
              Text(
                (content != null && content.isNotEmpty)
                    ? content
                    : 'Tafsir untuk sumber ini belum tersedia pada ayat ini.',
                style: textTheme.bodyLarge,
              ),
            ],
          );
        },
      ),
    );
  }
}
