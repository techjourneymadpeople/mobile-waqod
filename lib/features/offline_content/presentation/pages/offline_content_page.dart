import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:waqod/app/theme/app_colors.dart';
import 'package:waqod/app/theme/app_radius.dart';
import 'package:waqod/app/theme/app_spacing.dart';
import 'package:waqod/features/offline_content/domain/entities/offline_content_pack.dart';
import 'package:waqod/features/offline_content/presentation/providers/offline_content_providers.dart';
import 'package:waqod/shared/widgets/waqod_state_view.dart';
import 'package:waqod/shared/widgets/waqod_surface_card.dart';

/// Offline Content Manager page for explicit user-initiated downloads,
/// progress tracking, cancellation, validation, and storage management.
class OfflineContentPage extends ConsumerWidget {
  const OfflineContentPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offlineAsync = ref.watch(offlineContentProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Konten Offline'),
      ),
      body: offlineAsync.when(
        loading: () =>
            const WaqodLoadingView(message: 'Memuat status penyimpanan...'),
        error: (error, _) => WaqodErrorView(
          message: 'Gagal memuat status konten offline: $error',
          onRetry: () => ref.invalidate(offlineContentProvider),
        ),
        data: (viewState) => _OfflineContentBody(viewState: viewState),
      ),
    );
  }
}

class _OfflineContentBody extends ConsumerWidget {
  const _OfflineContentBody({required this.viewState});

  final OfflineContentViewState viewState;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final controller = ref.read(offlineContentProvider.notifier);

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.s16),
          children: [
            WaqodSurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Penyimpanan Konten Offline', style: textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.s4),
                  Text(
                    'Mode online adalah default. Unduh paket di bawah hanya untuk konten yang ingin Anda akses saat offline.',
                    style: textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  Wrap(
                    spacing: AppSpacing.s12,
                    runSpacing: AppSpacing.s8,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'Total terpakai: ${_formatBytes(viewState.totalStorageBytes)}',
                        style: textTheme.labelLarge?.copyWith(
                          color: colorScheme.primary,
                        ),
                      ),
                      if (viewState.totalStorageBytes > 0)
                        OutlinedButton.icon(
                          onPressed: () => _confirmDeleteAll(context, controller),
                          icon: const Icon(Icons.delete_outline_rounded),
                          label: const Text('Hapus Semua'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s12),
            for (final pack in viewState.packs) ...[
              _OfflinePackCard(
                pack: pack,
                onDownload: () => controller.startDownload(pack.id),
                onCancel: () => controller.cancelDownload(pack.id),
                onDelete: () => controller.deletePack(pack.id),
              ),
              const SizedBox(height: AppSpacing.s12),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDeleteAll(
    BuildContext context,
    OfflineContentController controller,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Semua Konten Offline?'),
        content: const Text(
          'Semua data Al-Qur\'an dan Hadis yang tersimpan offline akan dihapus. Anda dapat mengunduhnya kembali kapan saja.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.deleteAll();
    }
  }

  static String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 KB';
    if (bytes < 1024 * 1024) {
      final kb = (bytes / 1024).toStringAsFixed(1);
      return '$kb KB';
    }
    final mb = (bytes / (1024 * 1024)).toStringAsFixed(2);
    return '$mb MB';
  }
}

class _OfflinePackCard extends StatelessWidget {
  const _OfflinePackCard({
    required this.pack,
    required this.onDownload,
    required this.onCancel,
    required this.onDelete,
  });

  final OfflinePackState pack;
  final VoidCallback onDownload;
  final VoidCallback onCancel;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final semantic = context.semanticColors;

    return WaqodSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s4,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(pack.id.title, style: textTheme.titleMedium),
              _StatusChip(pack: pack, semantic: semantic),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(pack.id.description, style: textTheme.bodyMedium),
          if (pack.isBusy) ...[
            const SizedBox(height: AppSpacing.s12),
            LinearProgressIndicator(
              value: pack.status == OfflineDownloadStatus.validating
                  ? null
                  : pack.progress.clamp(0.0, 1.0),
            ),
            const SizedBox(height: AppSpacing.s4),
            Text(
              pack.status == OfflineDownloadStatus.validating
                  ? 'Memvalidasi integritas data...'
                  : 'Mengunduh ${pack.completedItems}/${pack.totalItems} (${(pack.progress * 100).round()}%)',
              style: textTheme.labelMedium,
            ),
          ],
          if (pack.status == OfflineDownloadStatus.failed &&
              pack.errorMessage != null) ...[
            const SizedBox(height: AppSpacing.s8),
            Text(
              pack.errorMessage!,
              style: textTheme.bodyMedium?.copyWith(color: colorScheme.error),
            ),
          ],
          const SizedBox(height: AppSpacing.s12),
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: [
              if (pack.status == OfflineDownloadStatus.notDownloaded ||
                  pack.status == OfflineDownloadStatus.cancelled)
                FilledButton.icon(
                  onPressed: onDownload,
                  icon: const Icon(Icons.download_rounded),
                  label: const Text('Unduh'),
                ),
              if (pack.status == OfflineDownloadStatus.failed)
                FilledButton.icon(
                  onPressed: onDownload,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Coba Lagi'),
                ),
              if (pack.isBusy)
                OutlinedButton.icon(
                  onPressed: onCancel,
                  icon: const Icon(Icons.close_rounded),
                  label: const Text('Batalkan'),
                ),
              if (pack.isCompleted)
                OutlinedButton.icon(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: const Text('Hapus'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.pack,
    required this.semantic,
  });

  final OfflinePackState pack;
  final WaqodSemanticColors semantic;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final (String label, Color bg, Color fg) = switch (pack.status) {
      OfflineDownloadStatus.notDownloaded => (
          'Online Saja',
          colorScheme.surfaceContainerHighest,
          colorScheme.onSurfaceVariant,
        ),
      OfflineDownloadStatus.downloading => (
          'Mengunduh',
          colorScheme.primaryContainer,
          colorScheme.onPrimaryContainer,
        ),
      OfflineDownloadStatus.validating => (
          'Validasi',
          colorScheme.primaryContainer,
          colorScheme.onPrimaryContainer,
        ),
      OfflineDownloadStatus.completed => (
          'Tersedia Offline • ${_OfflineContentBody._formatBytes(pack.sizeBytes ?? 0)}',
          colorScheme.primaryContainer,
          semantic.success,
        ),
      OfflineDownloadStatus.failed => (
          'Gagal',
          colorScheme.errorContainer,
          colorScheme.error,
        ),
      OfflineDownloadStatus.cancelled => (
          'Dibatalkan',
          colorScheme.surfaceContainerHighest,
          semantic.warning,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s4,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.smallBorder,
      ),
      child: Text(
        label,
        style: textTheme.labelMedium?.copyWith(
          color: fg,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
