/// Domain entity representing a synchronized Gregorian and Hijri date.
class CalendarDateInfo {
  const CalendarDateInfo({
    required this.gregorianDate,
    required this.gregorianFormatted,
    required this.hijriFormatted,
    required this.hijriDay,
    required this.hijriMonth,
    required this.hijriMonthName,
    required this.hijriYear,
    required this.method,
  });

  final DateTime gregorianDate;
  final String gregorianFormatted;
  final String hijriFormatted;
  final int hijriDay;
  final int hijriMonth;
  final String hijriMonthName;
  final int hijriYear;
  final String method;
}

/// Reference milestone on the Hijri calendar.
class IslamicEventReference {
  const IslamicEventReference({
    required this.hijriMonth,
    required this.hijriDay,
    required this.title,
  });

  final int hijriMonth;
  final int hijriDay;
  final String title;

  static const List<IslamicEventReference> all = [
    IslamicEventReference(
      hijriMonth: 1,
      hijriDay: 1,
      title: 'Tahun Baru Hijriah',
    ),
    IslamicEventReference(
      hijriMonth: 1,
      hijriDay: 10,
      title: 'Hari Asyura',
    ),
    IslamicEventReference(
      hijriMonth: 3,
      hijriDay: 12,
      title: 'Maulid Nabi Muhammad SAW',
    ),
    IslamicEventReference(
      hijriMonth: 7,
      hijriDay: 27,
      title: 'Isra Mi\'raj Nabi Muhammad SAW',
    ),
    IslamicEventReference(
      hijriMonth: 8,
      hijriDay: 15,
      title: 'Nisfu Sya\'ban',
    ),
    IslamicEventReference(
      hijriMonth: 9,
      hijriDay: 1,
      title: 'Awal Ramadan',
    ),
    IslamicEventReference(
      hijriMonth: 9,
      hijriDay: 17,
      title: 'Nuzulul Qur\'an',
    ),
    IslamicEventReference(
      hijriMonth: 10,
      hijriDay: 1,
      title: 'Hari Raya Idulfitri',
    ),
    IslamicEventReference(
      hijriMonth: 12,
      hijriDay: 9,
      title: 'Hari Arafah',
    ),
    IslamicEventReference(
      hijriMonth: 12,
      hijriDay: 10,
      title: 'Hari Raya Iduladha',
    ),
  ];

  static List<IslamicEventReference> forHijriMonth(int month) =>
      all.where((e) => e.hijriMonth == month).toList();
}
