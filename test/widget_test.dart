import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waqod/app/app.dart';

void main() {
  testWidgets('WaqodApp renders Phase 00 baseline shell', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: WaqodApp(),
      ),
    );

    expect(find.text('Waqod'), findsOneWidget);
    expect(find.text('Your Daily Islamic Companion'), findsOneWidget);
  });
}
