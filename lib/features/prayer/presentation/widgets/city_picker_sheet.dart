import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:waqod/app/theme/app_radius.dart';
import 'package:waqod/app/theme/app_spacing.dart';
import 'package:waqod/core/errors/app_exception.dart';
import 'package:waqod/features/prayer/domain/entities/prayer_models.dart';
import 'package:waqod/features/prayer/presentation/providers/prayer_providers.dart';
import 'package:waqod/shared/widgets/waqod_state_view.dart';

/// Modal bottom sheet for selecting a prayer schedule city/regency manually
/// or checking GPS permission contextually.
class CityPickerSheet extends ConsumerStatefulWidget {
  const CityPickerSheet({
    super.key,
    required this.onSelectCity,
  });

  final ValueChanged<PrayerCity> onSelectCity;

  @override
  ConsumerState<CityPickerSheet> createState() => _CityPickerSheetState();
}

class _CityPickerSheetState extends ConsumerState<CityPickerSheet> {
  String? _locationNotice;
  bool _checkingLocation = false;

  Future<void> _checkGpsLocation() async {
    setState(() {
      _checkingLocation = true;
      _locationNotice = null;
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _locationNotice =
              'Layanan lokasi perangkat nonaktif. Silakan pilih kota secara manual di bawah.';
        });
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        setState(() {
          _locationNotice =
              'Izin lokasi ditolak. Anda tetap dapat memilih kota/kabupaten secara manual.';
        });
        return;
      }

      final position = await Geolocator.getCurrentPosition();
      setState(() {
        _locationNotice =
            'Koordinat terdeteksi (${position.latitude.toStringAsFixed(2)}, ${position.longitude.toStringAsFixed(2)}). Pilih kota/kabupaten Anda dari daftar di bawah.';
      });
    } catch (_) {
      setState(() {
        _locationNotice =
            'Tidak dapat mendeteksi lokasi saat ini. Pilih kota secara manual.';
      });
    } finally {
      if (mounted) {
        setState(() => _checkingLocation = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final citiesAsync = ref.watch(prayerCityListProvider);
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.s24,
          AppSpacing.s24,
          AppSpacing.s24,
          AppSpacing.s24 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Pilih Kota / Kabupaten', style: textTheme.titleLarge),
            const SizedBox(height: AppSpacing.s12),
            TextField(
              onChanged: (value) => ref
                  .read(prayerCitySearchQueryProvider.notifier)
                  .setQuery(value),
              decoration: const InputDecoration(
                hintText: 'Cari kota atau kabupaten...',
                prefixIcon: Icon(Icons.search_rounded),
                border: OutlineInputBorder(
                  borderRadius: AppRadius.mediumBorder,
                ),
                isDense: true,
              ),
            ),
            const SizedBox(height: AppSpacing.s8),
            OutlinedButton.icon(
              onPressed: _checkingLocation ? null : _checkGpsLocation,
              icon: const Icon(Icons.my_location_rounded),
              label: Text(
                _checkingLocation
                    ? 'Memeriksa Lokasi...'
                    : 'Periksa Izin Lokasi GPS',
              ),
            ),
            if (_locationNotice != null) ...[
              const SizedBox(height: AppSpacing.s8),
              Text(_locationNotice!, style: textTheme.bodyMedium),
            ],
            const SizedBox(height: AppSpacing.s12),
            SizedBox(
              height: 300,
              child: citiesAsync.when(
                loading: () =>
                    const WaqodLoadingView(message: 'Memuat daftar kota...'),
                error: (error, _) {
                  final message = error is AppException
                      ? error.message
                      : 'Gagal memuat daftar kota.';
                  return WaqodErrorView(
                    message: message,
                    onRetry: () => ref.invalidate(prayerCityListProvider),
                  );
                },
                data: (cities) {
                  if (cities.isEmpty) {
                    return const WaqodEmptyView(
                      icon: Icons.location_off_outlined,
                      title: 'Kota Tidak Ditemukan',
                      message: 'Coba kata kunci kota atau kabupaten lain.',
                    );
                  }
                  return ListView.separated(
                    itemCount: cities.length,
                    separatorBuilder: (_, __) => const Divider(),
                    itemBuilder: (context, index) {
                      final city = cities[index];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(city.name),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () {
                          widget.onSelectCity(city);
                          Navigator.of(context).pop();
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
