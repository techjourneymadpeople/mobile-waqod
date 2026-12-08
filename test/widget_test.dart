import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waqod/app/app.dart';
import 'package:waqod/app/theme/app_colors.dart';
import 'package:waqod/app/theme/app_theme.dart';

void main() {
  group('WaqodApp Phase 01 Shell & Navigation', () {
    testWidgets('renders 5 bottom navigation destinations and switches tabs',
        (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const ProviderScope(
          child: WaqodApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);

      final navBar = find.byType(NavigationBar);
      expect(find.descendant(of: navBar, matching: find.text('Beranda')),
          findsOneWidget);
      expect(find.descendant(of: navBar, matching: find.text("Qur'an")),
          findsOneWidget);
      expect(find.descendant(of: navBar, matching: find.text('Salat')),
          findsOneWidget);
      expect(find.descendant(of: navBar, matching: find.text('Hadis')),
          findsOneWidget);
      expect(find.descendant(of: navBar, matching: find.text('Kalender')),
          findsOneWidget);

      await tester.tap(
        find.descendant(of: navBar, matching: find.text("Qur'an")),
      );
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text("Qur'an"),
        ),
        findsOneWidget,
      );
    });

    testWidgets('navigates to Settings from AppBar action', (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const ProviderScope(
          child: WaqodApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Pengaturan'));
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text('Pengaturan'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('renders without overflow at 320 dp width and 1.5x text scale',
        (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const ProviderScope(
          child: MediaQuery(
            data: MediaQueryData(
              size: Size(320, 640),
              textScaler: TextScaler.linear(1.5),
            ),
            child: WaqodApp(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(NavigationBar), findsOneWidget);
    });

    testWidgets('uses NavigationRail on tablet width (>= 600 dp)',
        (tester) async {
      tester.view.physicalSize = const Size(840, 1024);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const ProviderScope(
          child: WaqodApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('applies Light and Dark mode via themeModeProvider',
        (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const WaqodApp(),
        ),
      );
      await tester.pumpAndSettle();

      container.read(themeModeProvider.notifier).setThemeMode(ThemeMode.light);
      await tester.pumpAndSettle();
      var scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
      expect(scaffold.backgroundColor ?? Theme.of(tester.element(find.byType(Scaffold).first)).scaffoldBackgroundColor, AppColors.lightBackground);

      container.read(themeModeProvider.notifier).setThemeMode(ThemeMode.dark);
      await tester.pumpAndSettle();
      expect(
        Theme.of(tester.element(find.byType(Scaffold).first))
            .scaffoldBackgroundColor,
        AppColors.darkBackground,
      );
    });
  });
}
