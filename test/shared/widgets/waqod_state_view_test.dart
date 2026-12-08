import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waqod/app/theme/app_theme.dart';
import 'package:waqod/shared/widgets/waqod_state_view.dart';
import 'package:waqod/shared/widgets/waqod_surface_card.dart';

void main() {
  Widget wrapWithTheme(Widget child) {
    return MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(body: child),
    );
  }

  group('Shared UI components', () {
    testWidgets('WaqodLoadingView renders indicator and optional message',
        (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(const WaqodLoadingView(message: 'Memuat data...')),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Memuat data...'), findsOneWidget);
    });

    testWidgets('WaqodErrorView renders message and triggers retry callback',
        (tester) async {
      var retried = false;
      await tester.pumpWidget(
        wrapWithTheme(
          WaqodErrorView(
            message: 'Gagal memuat jadwal salat.',
            onRetry: () => retried = true,
          ),
        ),
      );

      expect(find.text('Terjadi Kesalahan'), findsOneWidget);
      expect(find.text('Gagal memuat jadwal salat.'), findsOneWidget);

      await tester.tap(find.text('Coba Lagi'));
      expect(retried, isTrue);
    });

    testWidgets('WaqodEmptyView renders title and message', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          const WaqodEmptyView(
            title: 'Belum Ada Bookmark',
            message: 'Ayat yang Anda simpan akan muncul di sini.',
          ),
        ),
      );

      expect(find.text('Belum Ada Bookmark'), findsOneWidget);
      expect(
        find.text('Ayat yang Anda simpan akan muncul di sini.'),
        findsOneWidget,
      );
    });

    testWidgets('WaqodOfflineView renders offline message and retry button',
        (tester) async {
      var retried = false;
      await tester.pumpWidget(
        wrapWithTheme(
          WaqodOfflineView(onRetry: () => retried = true),
        ),
      );

      expect(find.text('Konten Belum Tersedia Offline'), findsOneWidget);
      await tester.tap(find.text('Coba Muat Ulang'));
      expect(retried, isTrue);
    });

    testWidgets('WaqodSurfaceCard renders child and handles tap',
        (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        wrapWithTheme(
          WaqodSurfaceCard(
            onTap: () => tapped = true,
            child: const Text('Card Content'),
          ),
        ),
      );

      expect(find.text('Card Content'), findsOneWidget);
      await tester.tap(find.text('Card Content'));
      expect(tapped, isTrue);
    });
  });
}
