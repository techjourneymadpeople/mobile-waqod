/// Represents a selectable Indonesian city/regency for prayer schedules.
class PrayerCity {
  const PrayerCity({
    required this.id,
    required this.name,
  });

  final String id;
  final String name;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PrayerCity && id == other.id && name == other.name;

  @override
  int get hashCode => Object.hash(id, name);
}

/// The five daily fard prayers supporting notifications and countdowns.
enum PrayerName {
  subuh('Subuh', 101),
  dzuhur('Dzuhur', 102),
  ashar('Ashar', 103),
  maghrib('Maghrib', 104),
  isya('Isya', 105);

  const PrayerName(this.label, this.notificationId);

  final String label;
  final int notificationId;
}

/// Complete daily prayer schedule from MyQuran API v3.
class DailyPrayerSchedule {
  const DailyPrayerSchedule({
    required this.dateKey,
    required this.dateLabel,
    required this.imsak,
    required this.subuh,
    required this.terbit,
    required this.dhuha,
    required this.dzuhur,
    required this.ashar,
    required this.maghrib,
    required this.isya,
  });

  final String dateKey;
  final String dateLabel;
  final String imsak;
  final String subuh;
  final String terbit;
  final String dhuha;
  final String dzuhur;
  final String ashar;
  final String maghrib;
  final String isya;

  String timeFor(PrayerName prayer) => switch (prayer) {
        PrayerName.subuh => subuh,
        PrayerName.dzuhur => dzuhur,
        PrayerName.ashar => ashar,
        PrayerName.maghrib => maghrib,
        PrayerName.isya => isya,
      };

  List<({String label, String time, PrayerName? prayerName})> get allTimes => [
        (label: 'Imsak', time: imsak, prayerName: null),
        (label: 'Subuh', time: subuh, prayerName: PrayerName.subuh),
        (label: 'Terbit', time: terbit, prayerName: null),
        (label: 'Dhuha', time: dhuha, prayerName: null),
        (label: 'Dzuhur', time: dzuhur, prayerName: PrayerName.dzuhur),
        (label: 'Ashar', time: ashar, prayerName: PrayerName.ashar),
        (label: 'Maghrib', time: maghrib, prayerName: PrayerName.maghrib),
        (label: 'Isya', time: isya, prayerName: PrayerName.isya),
      ];

  /// Computes the next fard prayer relative to [now] in local timezone.
  ({PrayerName prayer, String time, Duration remaining}) nextPrayerFrom(
    DateTime now,
  ) {
    for (final prayer in PrayerName.values) {
      final time = timeFor(prayer);
      final scheduled = parseTimeOnDate(time, now);
      if (scheduled != null && scheduled.isAfter(now)) {
        return (
          prayer: prayer,
          time: time,
          remaining: scheduled.difference(now),
        );
      }
    }

    final tomorrowSubuh = parseTimeOnDate(
      subuh,
      now.add(const Duration(days: 1)),
    );
    return (
      prayer: PrayerName.subuh,
      time: subuh,
      remaining: tomorrowSubuh != null
          ? tomorrowSubuh.difference(now)
          : Duration.zero,
    );
  }

  static DateTime? parseTimeOnDate(String hhmm, DateTime date) {
    final parts = hhmm.split(':');
    if (parts.length != 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    return DateTime(date.year, date.month, date.day, hour, minute);
  }
}

/// Prayer schedule response with cache provenance flag.
class PrayerScheduleResult {
  const PrayerScheduleResult({
    required this.city,
    required this.provinceName,
    required this.schedule,
    this.isFromCache = false,
  });

  final PrayerCity city;
  final String provinceName;
  final DailyPrayerSchedule schedule;
  final bool isFromCache;
}

/// Azan notification sound behavior.
enum AzanAudioMode {
  defaultSound('Suara Notifikasi Sistem'),
  silent('Hening / Getar');

  const AzanAudioMode(this.label);

  final String label;
}

/// Local user preferences for prayer notifications.
class PrayerNotificationSettings {
  const PrayerNotificationSettings({
    this.enabled = false,
    this.perPrayerEnabled = const {
      PrayerName.subuh: true,
      PrayerName.dzuhur: true,
      PrayerName.ashar: true,
      PrayerName.maghrib: true,
      PrayerName.isya: true,
    },
    this.azanAudioMode = AzanAudioMode.defaultSound,
  });

  final bool enabled;
  final Map<PrayerName, bool> perPrayerEnabled;
  final AzanAudioMode azanAudioMode;

  bool isPrayerEnabled(PrayerName prayer) =>
      enabled && (perPrayerEnabled[prayer] ?? true);

  PrayerNotificationSettings copyWith({
    bool? enabled,
    Map<PrayerName, bool>? perPrayerEnabled,
    AzanAudioMode? azanAudioMode,
  }) {
    return PrayerNotificationSettings(
      enabled: enabled ?? this.enabled,
      perPrayerEnabled: perPrayerEnabled ?? this.perPrayerEnabled,
      azanAudioMode: azanAudioMode ?? this.azanAudioMode,
    );
  }
}
