/// Domain entity representing a Hadith from the MyQuran Encyclopedia.
class Hadith {
  const Hadith({
    required this.id,
    required this.arabicText,
    required this.indonesianText,
    this.grade,
    this.takhrij,
    this.hikmah,
    this.prevId,
    this.nextId,
  });

  final int id;
  final String arabicText;
  final String indonesianText;
  final String? grade;
  final String? takhrij;
  final String? hikmah;
  final int? prevId;
  final int? nextId;
}

/// Paginated list result for Hadith explore and search queries.
class HadithPageResult {
  const HadithPageResult({
    required this.items,
    required this.currentPage,
    required this.totalPages,
    required this.totalData,
    required this.hasNext,
    required this.hasPrev,
  });

  final List<Hadith> items;
  final int currentPage;
  final int totalPages;
  final int totalData;
  final bool hasNext;
  final bool hasPrev;
}

/// Locally persisted Hadith bookmark.
class HadithBookmark {
  const HadithBookmark({
    required this.id,
    required this.arabicText,
    required this.indonesianText,
    this.grade,
    this.takhrij,
    required this.createdAt,
  });

  final int id;
  final String arabicText;
  final String indonesianText;
  final String? grade;
  final String? takhrij;
  final DateTime createdAt;
}
