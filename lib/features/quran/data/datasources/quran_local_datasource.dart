import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:waqod/app/theme/app_typography.dart';
import 'package:waqod/features/quran/domain/entities/quran_reading_state.dart';

/// Local storage for Quran bookmarks, reading history, and Arabic typography preferences.
class QuranLocalDataSource {
  const QuranLocalDataSource(this._prefs);

  final SharedPreferences _prefs;

  static const String _bookmarksKey = 'waqod_quran_bookmarks';
  static const String _historyKey = 'waqod_quran_history';
  static const String _arabicFontSizeKey = 'waqod_quran_arabic_font_size';
  static const String _showTranslationKey = 'waqod_quran_show_translation';
  static const String _tafsirSourceKey = 'waqod_quran_tafsir_source';
  static const int _maxHistoryEntries = 20;

  Future<List<AyahBookmark>> getBookmarks() async {
    final raw = _prefs.getString(_bookmarksKey);
    if (raw == null || raw.isEmpty) return const [];

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(_bookmarkFromMap)
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (_) {
      return const [];
    }
  }

  Future<void> toggleBookmark(AyahBookmark bookmark) async {
    final current = List<AyahBookmark>.from(await getBookmarks());
    final existingIndex = current.indexWhere((b) => b.key == bookmark.key);
    if (existingIndex >= 0) {
      current.removeAt(existingIndex);
    } else {
      current.insert(0, bookmark);
    }
    final encoded = jsonEncode(current.map(_bookmarkToMap).toList());
    await _prefs.setString(_bookmarksKey, encoded);
  }

  Future<List<ReadingHistoryEntry>> getReadingHistory() async {
    final raw = _prefs.getString(_historyKey);
    if (raw == null || raw.isEmpty) return const [];

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(_historyFromMap)
          .toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    } catch (_) {
      return const [];
    }
  }

  Future<ReadingHistoryEntry?> getLastReadingPosition() async {
    final history = await getReadingHistory();
    return history.firstOrNull;
  }

  Future<void> saveReadingPosition(ReadingHistoryEntry entry) async {
    final current = List<ReadingHistoryEntry>.from(await getReadingHistory());
    current.removeWhere((item) => item.surahNumber == entry.surahNumber);
    current.insert(0, entry);
    if (current.length > _maxHistoryEntries) {
      current.removeRange(_maxHistoryEntries, current.length);
    }
    final encoded = jsonEncode(current.map(_historyToMap).toList());
    await _prefs.setString(_historyKey, encoded);
  }

  Future<QuranTypographySettings> getTypographySettings() async {
    final fontSize = _prefs.getDouble(_arabicFontSizeKey) ??
        AppTypography.defaultQuranFontSize;
    final showTranslation = _prefs.getBool(_showTranslationKey) ?? true;
    final tafsirName = _prefs.getString(_tafsirSourceKey);
    final tafsirSource = TafsirSource.values.firstWhere(
      (e) => e.name == tafsirName,
      orElse: () => TafsirSource.kemenagShort,
    );

    return QuranTypographySettings(
      arabicFontSize: fontSize.clamp(
        AppTypography.minQuranFontSize,
        AppTypography.maxQuranFontSize,
      ),
      showTranslation: showTranslation,
      tafsirSource: tafsirSource,
    );
  }

  Future<void> saveTypographySettings(QuranTypographySettings settings) async {
    await _prefs.setDouble(_arabicFontSizeKey, settings.arabicFontSize);
    await _prefs.setBool(_showTranslationKey, settings.showTranslation);
    await _prefs.setString(_tafsirSourceKey, settings.tafsirSource.name);
  }

  static Map<String, dynamic> _bookmarkToMap(AyahBookmark b) => {
        'surahNumber': b.surahNumber,
        'surahName': b.surahName,
        'ayahNumber': b.ayahNumber,
        'arabicText': b.arabicText,
        'translation': b.translation,
        'createdAt': b.createdAt.toIso8601String(),
      };

  static AyahBookmark _bookmarkFromMap(Map<String, dynamic> m) => AyahBookmark(
        surahNumber: (m['surahNumber'] as num).toInt(),
        surahName: m['surahName'] as String,
        ayahNumber: (m['ayahNumber'] as num).toInt(),
        arabicText: m['arabicText'] as String,
        translation: m['translation'] as String,
        createdAt: DateTime.parse(m['createdAt'] as String),
      );

  static Map<String, dynamic> _historyToMap(ReadingHistoryEntry e) => {
        'surahNumber': e.surahNumber,
        'surahName': e.surahName,
        'ayahNumber': e.ayahNumber,
        'updatedAt': e.updatedAt.toIso8601String(),
      };

  static ReadingHistoryEntry _historyFromMap(Map<String, dynamic> m) =>
      ReadingHistoryEntry(
        surahNumber: (m['surahNumber'] as num).toInt(),
        surahName: m['surahName'] as String,
        ayahNumber: (m['ayahNumber'] as num).toInt(),
        updatedAt: DateTime.parse(m['updatedAt'] as String),
      );
}
