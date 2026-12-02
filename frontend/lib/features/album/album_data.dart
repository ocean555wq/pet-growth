import 'dart:io';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../app/providers.dart';
import '../../core/api_exception.dart';
import '../../data/models/models.dart';

/// 相册翻页大小：与服务端单页上限 100 解耦，减少首屏等待。
const int albumPageSize = 30;

/// FIG.23 时间轴分页状态：已加载照片 + 服务端总数。
class AlbumTimelineState {
  const AlbumTimelineState({
    required this.photos,
    required this.total,
    required this.page,
    this.loadingMore = false,
    this.loadMoreError,
  });

  final List<Photo> photos;
  final int total;
  final int page;
  final bool loadingMore;
  final String? loadMoreError;

  bool get hasMore => photos.length < total;

  AlbumTimelineState copyWith({
    bool? loadingMore,
    String? loadMoreError,
    bool clearLoadMoreError = false,
  }) =>
      AlbumTimelineState(
        photos: photos,
        total: total,
        page: page,
        loadingMore: loadingMore ?? this.loadingMore,
        loadMoreError:
            clearLoadMoreError ? null : (loadMoreError ?? this.loadMoreError),
      );
}

class PhotoTimelineController
    extends AutoDisposeFamilyAsyncNotifier<AlbumTimelineState, int> {
  @override
  Future<AlbumTimelineState> build(int petId) async {
    final page = await _fetch(petId, 1);
    return AlbumTimelineState(
      photos: page.list,
      total: page.total,
      page: page.page,
    );
  }

  Future<PhotoPage> _fetch(int petId, int page) async {
    final result = await ref
        .read(photoRepositoryProvider)
        .timeline(petId, page: page, size: albumPageSize);
    final error = result.error;
    if (error != null) throw error;
    return result.requireData();
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || current.loadingMore || !current.hasMore) return;
    state = AsyncData(
      current.copyWith(loadingMore: true, clearLoadMoreError: true),
    );
    try {
      final page = await _fetch(arg, current.page + 1);
      final seen = current.photos.map((photo) => photo.id).toSet();
      final merged = <Photo>[
        ...current.photos,
        ...page.list.where((photo) => !seen.contains(photo.id)),
      ];
      state = AsyncData(AlbumTimelineState(
        photos: merged,
        total: page.total,
        page: page.page,
      ));
    } catch (error) {
      final message = error is ApiException
          ? error.userMessage
          : '加载更多失败，请稍后重试';
      state = AsyncData(
        current.copyWith(loadingMore: false, loadMoreError: message),
      );
    }
  }
}

final photoTimelineProvider = AsyncNotifierProvider.autoDispose
    .family<PhotoTimelineController, AlbumTimelineState, int>(
  PhotoTimelineController.new,
);

/// FIG.24 / FIG.25 / FIG.26 单张照片。
final photoDetailProvider =
    FutureProvider.autoDispose.family<Photo, int>((ref, photoId) async {
  final result = await ref.watch(photoRepositoryProvider).detail(photoId);
  final error = result.error;
  if (error != null) throw error;
  return result.requireData();
});

/// 相册选择器返回的文件信息。
class PickedImage {
  const PickedImage({
    required this.path,
    required this.fileName,
    required this.sizeBytes,
  });

  final String path;
  final String fileName;
  final int sizeBytes;

  String get extension {
    final dot = fileName.lastIndexOf('.');
    return dot < 0 ? '' : fileName.substring(dot + 1).toLowerCase();
  }
}

/// 相册选择服务：Widget 测试用假实现替换，避免触碰平台插件。
abstract class GalleryPicker {
  Future<PickedImage?> pick();
}

class DeviceGalleryPicker implements GalleryPicker {
  @override
  Future<PickedImage?> pick() async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (file == null) return null;
    return PickedImage(
      path: file.path,
      fileName: file.name,
      sizeBytes: await file.length(),
    );
  }
}

final galleryPickerProvider = Provider<GalleryPicker>(
  (ref) => DeviceGalleryPicker(),
);

/// 待上传文件仓库：选中的文件先落盘到 App 目录，
/// 这样离开确认弹层或进入 FIG.27 后仍能重试。
abstract class UploadFileStore {
  Future<String> stage(PickedImage image);

  Future<void> discard(String path);

  /// 暂存目录当前占用字节数，用于「我的 · 本机缓存」统计。
  Future<int> sizeInBytes();

  /// 清空暂存目录：登出、清除缓存、启动清孤儿共用。
  Future<void> clearAll();
}

class DeviceUploadFileStore implements UploadFileStore {
  /// [documentsDirectory] 仅测试注入；生产默认取 App 文档目录。
  DeviceUploadFileStore({Future<Directory> Function()? documentsDirectory})
      : _documentsDirectory =
            documentsDirectory ?? getApplicationDocumentsDirectory;

  final Future<Directory> Function() _documentsDirectory;

  Future<Directory> _uploadsDirectory() async {
    final base = await _documentsDirectory();
    return Directory('${base.path}/uploads');
  }

  @override
  Future<String> stage(PickedImage image) async {
    final dir = await _uploadsDirectory();
    await dir.create(recursive: true);
    final name = image.fileName.isEmpty ? 'photo' : image.fileName;
    final target =
        '${dir.path}/${DateTime.now().microsecondsSinceEpoch}_$name';
    await File(image.path).copy(target);
    return target;
  }

  @override
  Future<void> discard(String path) async {
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }

  @override
  Future<int> sizeInBytes() async {
    final dir = await _uploadsDirectory();
    if (!await dir.exists()) return 0;
    var total = 0;
    await for (final entity
        in dir.list(recursive: true, followLinks: false)) {
      if (entity is File) {
        total += await entity.length();
      }
    }
    return total;
  }

  @override
  Future<void> clearAll() async {
    final dir = await _uploadsDirectory();
    if (!await dir.exists()) return;
    await for (final entity in dir.list(followLinks: false)) {
      await entity.delete(recursive: true);
    }
  }
}

final uploadFileStoreProvider = Provider<UploadFileStore>(
  (ref) => DeviceUploadFileStore(),
);

/// 一次尚未完成的上传。重试时必须复用 [clientRequestId] 保证幂等。
class PendingUpload {
  const PendingUpload({
    required this.stagedPath,
    required this.fileName,
    required this.sizeBytes,
    required this.petId,
    required this.petName,
    required this.shotDate,
    required this.description,
    required this.clientRequestId,
    this.errorMessage,
  });

  final String stagedPath;
  final String fileName;
  final int sizeBytes;
  final int petId;
  final String petName;
  final DateTime shotDate;
  final String description;
  final String clientRequestId;
  final String? errorMessage;

  PendingUpload copyWith({String? errorMessage}) => PendingUpload(
        stagedPath: stagedPath,
        fileName: fileName,
        sizeBytes: sizeBytes,
        petId: petId,
        petName: petName,
        shotDate: shotDate,
        description: description,
        clientRequestId: clientRequestId,
        errorMessage: errorMessage ?? this.errorMessage,
      );
}

class PendingUploadController extends StateNotifier<PendingUpload?> {
  PendingUploadController() : super(null);

  void set(PendingUpload value) => state = value;

  void fail(String message) {
    final current = state;
    if (current == null) return;
    state = current.copyWith(errorMessage: message);
  }

  void clear() => state = null;
}

/// 上传失败队列。仅内存保存，重启后清空（契约 §11 的 Mock 语义）。
final pendingUploadProvider =
    StateNotifierProvider<PendingUploadController, PendingUpload?>(
  (ref) => PendingUploadController(),
);

/// 契约未提供客户端请求 ID 生成规则，这里自实现 UUID v4 以满足 ≤64 字符与幂等。
String newClientRequestId() {
  final random = Random.secure();
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  final hex =
      bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
      '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}

String formatFileSize(int bytes) {
  if (bytes <= 0) return '0 B';
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

String _two(int value) => value.toString().padLeft(2, '0');

/// 时间轴日期：2026.11.30。
String albumDateLabel(DateTime value) =>
    '${value.year}.${_two(value.month)}.${_two(value.day)}';

/// 月份分组标题：2026 年 11 月。
String albumMonthLabel(DateTime value) => '${value.year} 年 ${value.month} 月';

/// 月份分组键。
String albumMonthKey(DateTime value) =>
    '${value.year}-${_two(value.month)}';

/// 网格角标：11.30。
String albumDayBadge(DateTime value) =>
    '${_two(value.month)}.${_two(value.day)}';

/// 相册时间范围（列表已按拍摄日期降序）：2026.09 — 2026.11。
String albumRangeLabel(List<Photo> photos) {
  if (photos.isEmpty) return '';
  DateTime earliest = photos.first.shotDate;
  DateTime latest = photos.first.shotDate;
  for (final photo in photos) {
    if (photo.shotDate.isBefore(earliest)) earliest = photo.shotDate;
    if (photo.shotDate.isAfter(latest)) latest = photo.shotDate;
  }
  return '${earliest.year}.${_two(earliest.month)} — '
      '${latest.year}.${_two(latest.month)}';
}
