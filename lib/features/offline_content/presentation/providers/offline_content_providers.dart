import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:waqod/core/network/dio_client.dart';
import 'package:waqod/core/services/preferences_service.dart';
import 'package:waqod/features/offline_content/data/datasources/offline_content_local_store.dart';
import 'package:waqod/features/offline_content/data/repositories/offline_content_repository_impl.dart';
import 'package:waqod/features/offline_content/domain/entities/offline_content_pack.dart';
import 'package:waqod/features/offline_content/domain/repositories/offline_content_repository.dart';

final offlineContentLocalStoreProvider =
    Provider<OfflineContentLocalStore>((ref) {
  return OfflineContentLocalStore(ref.watch(sharedPreferencesProvider));
});

final offlineContentRepositoryProvider =
    Provider<OfflineContentRepository>((ref) {
  return OfflineContentRepositoryImpl(
    ref.watch(dioClientProvider),
    ref.watch(offlineContentLocalStoreProvider),
  );
});

class OfflineContentViewState {
  const OfflineContentViewState({
    required this.packs,
    required this.totalStorageBytes,
  });

  final List<OfflinePackState> packs;
  final int totalStorageBytes;

  OfflineContentViewState copyWith({
    List<OfflinePackState>? packs,
    int? totalStorageBytes,
  }) {
    return OfflineContentViewState(
      packs: packs ?? this.packs,
      totalStorageBytes: totalStorageBytes ?? this.totalStorageBytes,
    );
  }
}

class OfflineContentController extends AsyncNotifier<OfflineContentViewState> {
  final Map<OfflinePackId, StreamSubscription<OfflinePackState>>
      _subscriptions = {};

  @override
  Future<OfflineContentViewState> build() async {
    ref.onDispose(() {
      for (final sub in _subscriptions.values) {
        sub.cancel();
      }
      _subscriptions.clear();
    });

    return _load();
  }

  Future<OfflineContentViewState> _load() async {
    final repo = ref.read(offlineContentRepositoryProvider);
    final packs = await repo.loadAllPackStates();
    final totalBytes = await repo.getTotalStorageBytes();
    return OfflineContentViewState(
      packs: packs,
      totalStorageBytes: totalBytes,
    );
  }

  void startDownload(OfflinePackId packId) {
    final current = state.valueOrNull;
    if (current == null) return;
    final target = current.packs.firstWhere((p) => p.id == packId);
    if (target.isBusy || target.isCompleted) return;
    if (_subscriptions.containsKey(packId)) return;

    final repo = ref.read(offlineContentRepositoryProvider);
    final sub = repo.downloadPack(packId).listen(
      (packState) async {
        final latest = state.valueOrNull;
        if (latest == null) return;
        final updatedPacks = [
          for (final item in latest.packs)
            if (item.id == packId) packState else item,
        ];
        final totalBytes = packState.isCompleted
            ? await repo.getTotalStorageBytes()
            : latest.totalStorageBytes;
        state = AsyncData<OfflineContentViewState>(
          latest.copyWith(packs: updatedPacks, totalStorageBytes: totalBytes),
        );
      },
      onDone: () {
        _subscriptions.remove(packId);
      },
    );
    _subscriptions[packId] = sub;
  }

  Future<void> cancelDownload(OfflinePackId packId) async {
    await ref.read(offlineContentRepositoryProvider).cancelDownload(packId);
    await _subscriptions.remove(packId)?.cancel();
    final current = state.valueOrNull;
    if (current == null) return;
    final updatedPacks = [
      for (final item in current.packs)
        if (item.id == packId)
          OfflinePackState(
            id: packId,
            status: OfflineDownloadStatus.cancelled,
          )
        else
          item,
    ];
    state = AsyncData<OfflineContentViewState>(
      current.copyWith(packs: updatedPacks),
    );
  }

  Future<void> deletePack(OfflinePackId packId) async {
    await ref.read(offlineContentRepositoryProvider).deletePack(packId);
    state = AsyncData<OfflineContentViewState>(await _load());
  }

  Future<void> deleteAll() async {
    for (final packId in _subscriptions.keys.toList()) {
      await ref.read(offlineContentRepositoryProvider).cancelDownload(packId);
      await _subscriptions.remove(packId)?.cancel();
    }
    await ref.read(offlineContentRepositoryProvider).deleteAllPacks();
    state = AsyncData<OfflineContentViewState>(await _load());
  }
}

final offlineContentProvider =
    AsyncNotifierProvider<OfflineContentController, OfflineContentViewState>(
  OfflineContentController.new,
);
