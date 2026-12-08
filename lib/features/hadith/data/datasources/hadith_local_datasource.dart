import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:waqod/features/hadith/domain/entities/hadith.dart';

/// Local persistence for Hadith bookmarks using [SharedPreferences].
class HadithLocalDataSource {
  const HadithLocalDataSource(this._prefs);

  final SharedPreferences _prefs;

  static const String _bookmarksKey = 'waqod_hadith_bookmarks';

  Future<List<HadithBookmark>> getBookmarks() async {
    final raw = _prefs.getString(_bookmarksKey);
    if (raw == null || raw.isEmpty) return const [];

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(_fromMap)
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (_) {
      return const [];
    }
  }

  Future<void> toggleBookmark(HadithBookmark bookmark) async {
    final current = List<HadithBookmark>.from(await getBookmarks());
    final existingIndex = current.indexWhere((b) => b.id == bookmark.id);
    if (existingIndex >= 0) {
      current.removeAt(existingIndex);
    } else {
      current.insert(0, bookmark);
    }
    await _prefs.setString(
      _bookmarksKey,
      jsonEncode(current.map(_toMap).toList()),
    );
  }

  static Map<String, dynamic> _toMap(HadithBookmark b) => {
        'id': b.id,
        'arabicText': b.arabicText,
        'indonesianText': b.indonesianText,
        'grade': b.grade,
        'takhrij': b.takhrij,
        'createdAt': b.createdAt.toIso8601String(),
      };

  static HadithBookmark _fromMap(Map<String, dynamic> m) => HadithBookmark(
        id: (m['id'] as num).toInt(),
        arabicText: (m['arabicText'] as String?) ?? '',
        indonesianText: (m['indonesianText'] as String?) ?? '',
        grade: m['grade'] as String?,
        takhrij: m['takhrij'] as String?,
        createdAt: DateTime.parse(m['createdAt'] as String),
      );
}
