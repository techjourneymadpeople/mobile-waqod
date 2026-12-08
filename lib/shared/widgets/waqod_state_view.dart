import 'package:flutter/material.dart';
import 'package:waqod/app/theme/app_colors.dart';
import 'package:waqod/app/theme/app_radius.dart';
import 'package:waqod/app/theme/app_spacing.dart';

/// Displays a centered loading indicator with an optional status message.
class WaqodLoadingView extends StatelessWidget {
  const WaqodLoadingView({
    super.key,
    this.message,
  });

  final String? message;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: colorScheme.primary),
            if (message != null) ...[
              const SizedBox(height: AppSpacing.s16),
              Text(
                message!,
                style: textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Displays a recoverable error state with an optional retry action.
class WaqodErrorView extends StatelessWidget {
  const WaqodErrorView({
    super.key,
    required this.message,
    this.title = 'Terjadi Kesalahan',
    this.onRetry,
    this.retryLabel = 'Coba Lagi',
  });

  final String title;
  final String message;
  final VoidCallback? onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return _StateMessageLayout(
      icon: Icons.error_outline_rounded,
      iconColor: colorScheme.error,
      iconBackground: colorScheme.errorContainer,
      title: title,
      message: message,
      action: onRetry == null
          ? null
          : FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(retryLabel),
            ),
    );
  }
}

/// Displays an empty state when no items or records are available.
class WaqodEmptyView extends StatelessWidget {
  const WaqodEmptyView({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.inbox_outlined,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return _StateMessageLayout(
      icon: icon,
      iconColor: colorScheme.primary,
      iconBackground: colorScheme.primaryContainer,
      title: title,
      message: message,
      action: action,
    );
  }
}

/// Displays an explicit offline-unavailable state when content is not downloaded locally.
class WaqodOfflineView extends StatelessWidget {
  const WaqodOfflineView({
    super.key,
    this.title = 'Konten Belum Tersedia Offline',
    this.message =
        'Hubungkan ke internet untuk memuat konten ini, atau unduh terlebih dahulu dari Pengaturan Konten Offline.',
    this.onRetry,
    this.retryLabel = 'Coba Muat Ulang',
  });

  final String title;
  final String message;
  final VoidCallback? onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    final colorScheme = Theme.of(context).colorScheme;

    return _StateMessageLayout(
      icon: Icons.cloud_off_rounded,
      iconColor: semantic.warning,
      iconBackground: colorScheme.surfaceContainerHighest,
      title: title,
      message: message,
      action: onRetry == null
          ? null
          : OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(retryLabel),
            ),
    );
  }
}

class _StateMessageLayout extends StatelessWidget {
  const _StateMessageLayout({
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.s24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: AppRadius.largeBorder,
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 28,
                ),
              ),
              const SizedBox(height: AppSpacing.s16),
              Text(
                title,
                style: textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.s8),
              Text(
                message,
                style: textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              if (action != null) ...[
                const SizedBox(height: AppSpacing.s24),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
