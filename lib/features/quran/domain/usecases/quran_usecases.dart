import 'package:waqod/core/network/api_result.dart';
import 'package:waqod/features/quran/domain/entities/surah.dart';
import 'package:waqod/features/quran/domain/repositories/quran_repository.dart';

/// Fetches the list of 114 Surahs.
class GetSurahsUseCase {
  const GetSurahsUseCase(this._repository);

  final QuranRepository _repository;

  Future<ApiResult<List<SurahSummary>>> call() => _repository.getSurahs();
}

/// Fetches a Surah's details and ordered Ayahs.
class GetSurahDetailUseCase {
  const GetSurahDetailUseCase(this._repository);

  final QuranRepository _repository;

  Future<ApiResult<SurahDetail>> call(int surahNumber) =>
      _repository.getSurahDetail(surahNumber);
}
