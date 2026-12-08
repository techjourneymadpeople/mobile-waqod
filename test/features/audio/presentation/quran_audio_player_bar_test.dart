import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waqod/app/theme/app_theme.dart';
import 'package:waqod/features/audio/domain/entities/audio_track.dart';
import 'package:waqod/features/audio/presentation/providers/audio_player_provider.dart';
import 'package:waqod/features/audio/presentation/widgets/quran_audio_player_bar.dart';

import 'audio_player_provider_test.dart';

const _track = AudioTrack(
  id: '1:1',
  title: 'Al-Fatihah • Ayat 1',
  subtitle: 'Murottal Surah Al-Fatihah',
  url: 'https://cdn.myquran.com/audio/ayah/001001.mp3',
  surahNumber: 1,
  ayahNumber: 1,
);

void main() {
  group('QuranAudioPlayerBar', () {
    testWidgets('renders active track controls and handles play/pause/repeat',
        (tester) async {
      final gateway = FakeAudioPlayerGateway();
      final container = ProviderContainer(
        overrides: [
          audioPlayerGatewayProvider.overrideWithValue(gateway),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const Scaffold(
              bottomNavigationBar: QuranAudioPlayerBar(),
            ),
          ),
        ),
      );

      expect(find.text('Al-Fatihah • Ayat 1'), findsNothing);

      await container.read(audioPlayerProvider.notifier).playQueue([_track]);
      await tester.pumpAndSettle();

      expect(find.text('Al-Fatihah • Ayat 1'), findsOneWidget);
      expect(find.byTooltip('Jeda'), findsOneWidget);

      await tester.tap(find.byTooltip('Jeda'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Putar'), findsOneWidget);

      await tester.tap(find.byTooltip('Ulangi: Mati'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Ulangi: Ulang Ayat'), findsOneWidget);

      await tester.tap(find.byTooltip('Tutup Pemutar'));
      await tester.pumpAndSettle();
      expect(find.text('Al-Fatihah • Ayat 1'), findsNothing);
    });

    testWidgets('renders error state and retries', (tester) async {
      final gateway = FakeAudioPlayerGateway()..shouldThrowOnSetQueue = true;
      final container = ProviderContainer(
        overrides: [
          audioPlayerGatewayProvider.overrideWithValue(gateway),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const Scaffold(
              bottomNavigationBar: QuranAudioPlayerBar(),
            ),
          ),
        ),
      );

      await container.read(audioPlayerProvider.notifier).playQueue([_track]);
      await tester.pumpAndSettle();

      expect(find.text('Coba Lagi'), findsOneWidget);

      gateway.shouldThrowOnSetQueue = false;
      await tester.tap(find.text('Coba Lagi'));
      await tester.pumpAndSettle();

      expect(find.byTooltip('Jeda'), findsOneWidget);
    });

    testWidgets('renders without overflow at 320 dp width and 1.5x text scale',
        (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final gateway = FakeAudioPlayerGateway();
      final container = ProviderContainer(
        overrides: [
          audioPlayerGatewayProvider.overrideWithValue(gateway),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const MediaQuery(
              data: MediaQueryData(
                size: Size(320, 640),
                textScaler: TextScaler.linear(1.5),
              ),
              child: Scaffold(
                bottomNavigationBar: QuranAudioPlayerBar(),
              ),
            ),
          ),
        ),
      );

      await container.read(audioPlayerProvider.notifier).playQueue([_track]);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}
