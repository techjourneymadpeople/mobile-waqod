import 'package:flutter/material.dart';

/// Root widget for the Waqod application.
///
/// Phase 00 provides a minimal Material 3 baseline shell.
/// Full design tokens, Light/Dark themes, and GoRouter navigation
/// are scheduled for Phase 01.
class WaqodApp extends StatelessWidget {
  const WaqodApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Waqod',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF145A45)),
      ),
      home: const _PhaseZeroPlaceholderPage(),
    );
  }
}

class _PhaseZeroPlaceholderPage extends StatelessWidget {
  const _PhaseZeroPlaceholderPage();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Waqod',
                style: textTheme.headlineLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'Your Daily Islamic Companion',
                style: textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
