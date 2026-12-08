/// Centralized environment and API configuration for MyQuran API v3.
///
/// All endpoint paths below are verified against the official OpenAPI spec
/// at [apiDocsUrl].
abstract final class ApiConstants {
  /// Base URL for MyQuran API v3, overridable via `--dart-define=MYQURAN_BASE_URL=...`.
  static const String baseUrl = String.fromEnvironment(
    'MYQURAN_BASE_URL',
    defaultValue: 'https://api.myquran.com/v3',
  );

  /// Official API documentation reference.
  static const String apiDocsUrl = 'https://api.myquran.com/v3/doc';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);
  static const Duration sendTimeout = Duration(seconds: 15);

  /// Default city ID (KOTA JAKARTA) used before user selects a custom location.
  static const String defaultCityId = '58a2fc6ed39fd083f55d4182bf88826d';

  // Verified MyQuran API v3 endpoints
  static const String calendarTodayEndpoint = '/cal/today';
  static const String quranSurahsEndpoint = '/quran';
  static const String quranRandomEndpoint = '/quran/random';
  static const String hadithEncRandomEndpoint = '/hadis/enc/random';
  static const String hadithExploreEndpoint = '/hadis/enc/explore';
  static const String prayerCitiesAllEndpoint = '/sholat/kabkota/semua';

  static String hadithShowEndpoint(int id) => '/hadis/enc/show/$id';

  static String hadithSearchEndpoint(String keyword) =>
      '/hadis/enc/cari/${Uri.encodeComponent(keyword)}';

  static String quranSurahDetailEndpoint(int surahNumber) =>
      '/quran/$surahNumber';

  static String prayerCitySearchEndpoint(String keyword) =>
      '/sholat/kabkota/cari/${Uri.encodeComponent(keyword)}';

  static String prayerScheduleTodayEndpoint(String cityId) =>
      '/sholat/jadwal/$cityId/today';

  static String prayerSchedulePeriodEndpoint(String cityId, String period) =>
      '/sholat/jadwal/$cityId/$period';

  static String calendarGregorianToHijriEndpoint(String yyyyMmDd) =>
      '/cal/hijr/$yyyyMmDd';

  static String calendarHijriToGregorianEndpoint(String yyyyMmDd) =>
      '/cal/ce/$yyyyMmDd';
}
