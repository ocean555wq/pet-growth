import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/api_exception.dart';
import '../../data/models/models.dart';

/// FIG.17 / FIG.18 参考样本列表。
/// 服务端单页上限 100，当前种子数据一页即可覆盖，不做翻页。
final sampleListProvider =
    FutureProvider.autoDispose.family<SamplePage, int>((ref, petId) async {
  final result = await ref
      .watch(sampleRepositoryProvider)
      .list(petId, page: 1, size: 100);
  final error = result.error;
  if (error != null) throw error;
  return result.requireData();
});

/// §8 端侧识别的样本门槛、相似度阈值和候选数量。
final recognizeConfigProvider =
    FutureProvider.autoDispose<RecognizeConfig>((ref) async {
  final result = await ref.watch(configRepositoryProvider).recognize();
  final error = result.error;
  if (error != null) throw error;
  return result.requireData();
});

/// 样本候选翻页大小。
const int availablePhotosPageSize = 30;

/// 可挑选的候选照片：时间轴中尚未登记为样本的照片。
class AvailablePhotosState {
  const AvailablePhotosState({
    required this.photos,
    required this.scanned,
    required this.totalPhotos,
    required this.page,
    this.loadingMore = false,
    this.loadMoreError,
  });

  /// 已加载且未被登记为样本的照片。
  final List<Photo> photos;

  /// 已扫描的时间轴照片数（含已被登记为样本的）。
  final int scanned;
  final int totalPhotos;
  final int page;
  final bool loadingMore;
  final String? loadMoreError;

  bool get hasMore => scanned < totalPhotos;
}

class AvailablePhotosController
    extends AutoDisposeFamilyAsyncNotifier<AvailablePhotosState, int> {
  @override
  Future<AvailablePhotosState> build(int petId) async {
    final page = await _fetch(petId, 1);
    return AvailablePhotosState(
      photos: page.list.where((photo) => !photo.isSample).toList(),
      scanned: page.list.length,
      totalPhotos: page.total,
      page: page.page,
    );
  }

  Future<PhotoPage> _fetch(int petId, int page) async {
    final result = await ref
        .read(photoRepositoryProvider)
        .timeline(petId, page: page, size: availablePhotosPageSize);
    final error = result.error;
    if (error != null) throw error;
    return result.requireData();
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || current.loadingMore || !current.hasMore) return;
    state = AsyncData(AvailablePhotosState(
      photos: current.photos,
      scanned: current.scanned,
      totalPhotos: current.totalPhotos,
      page: current.page,
      loadingMore: true,
    ));
    try {
      final page = await _fetch(arg, current.page + 1);
      final seen = current.photos.map((photo) => photo.id).toSet();
      final merged = <Photo>[
        ...current.photos,
        ...page.list
            .where((photo) => !photo.isSample && !seen.contains(photo.id)),
      ];
      state = AsyncData(AvailablePhotosState(
        photos: merged,
        scanned: current.scanned + page.list.length,
        totalPhotos: page.total,
        page: page.page,
      ));
    } catch (error) {
      final message = error is ApiException
          ? error.userMessage
          : '加载更多失败，请稍后重试';
      state = AsyncData(AvailablePhotosState(
        photos: current.photos,
        scanned: current.scanned,
        totalPhotos: current.totalPhotos,
        page: current.page,
        loadMoreError: message,
      ));
    }
  }
}

final availablePhotosProvider = AsyncNotifierProvider.autoDispose
    .family<AvailablePhotosController, AvailablePhotosState, int>(
  AvailablePhotosController.new,
);
