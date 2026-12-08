import 'package:waqod/features/hadith/domain/entities/hadith.dart';

/// Typed response parser for `/hadis/enc/explore` and `/hadis/enc/cari/{keyword}`.
class HadithListResponseModel {
  const HadithListResponseModel({required this.pageResult});

  final HadithPageResult pageResult;

  factory HadithListResponseModel.fromJson(Map<String, dynamic> json) {
    if (json['status'] != true) {
      throw const FormatException('API status was false for hadith list');
    }
    final data = json['data'];
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Missing data object in hadith list');
    }

    final paging = data['paging'] as Map<String, dynamic>?;
    final list = data['hadis'];
    if (list is! List) {
      throw const FormatException('Missing hadis list in response');
    }

    final items = <Hadith>[];
    for (final raw in list) {
      if (raw is! Map<String, dynamic>) continue;
      items.add(_parseHadith(raw));
    }

    return HadithListResponseModel(
      pageResult: HadithPageResult(
        items: items,
        currentPage: (paging?['current'] as num?)?.toInt() ?? 1,
        totalPages: (paging?['total_pages'] as num?)?.toInt() ?? 1,
        totalData: (paging?['total_data'] as num?)?.toInt() ?? items.length,
        hasNext: (paging?['has_next'] as bool?) ?? false,
        hasPrev: (paging?['has_prev'] as bool?) ?? false,
      ),
    );
  }
}

/// Typed response parser for `/hadis/enc/show/{id}`.
class HadithDetailResponseModel {
  const HadithDetailResponseModel({required this.hadith});

  final Hadith hadith;

  factory HadithDetailResponseModel.fromJson(Map<String, dynamic> json) {
    if (json['status'] != true) {
      throw const FormatException('API status was false for hadith detail');
    }
    final data = json['data'];
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Missing data object in hadith detail');
    }
    return HadithDetailResponseModel(hadith: _parseHadith(data));
  }
}

Hadith _parseHadith(Map<String, dynamic> raw) {
  final id = (raw['id'] as num?)?.toInt();
  if (id == null) {
    throw const FormatException('Missing id in hadith item');
  }

  final rawText = raw['text'];
  String arabicText = '';
  String indonesianText = '';

  if (rawText is Map<String, dynamic>) {
    arabicText = (rawText['ar'] as String?) ?? '';
    indonesianText = (rawText['id'] as String?) ?? '';
  } else if (rawText is String) {
    indonesianText = rawText;
  } else {
    throw const FormatException('Invalid text field in hadith item');
  }

  return Hadith(
    id: id,
    arabicText: arabicText,
    indonesianText: indonesianText,
    grade: raw['grade'] as String?,
    takhrij: raw['takhrij'] as String?,
    hikmah: raw['hikmah'] as String?,
    prevId: (raw['prev'] as num?)?.toInt(),
    nextId: (raw['next'] as num?)?.toInt(),
  );
}
