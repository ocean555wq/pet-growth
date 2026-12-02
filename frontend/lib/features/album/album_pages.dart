import 'dart:io';
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/api_exception.dart';
import '../../core/error_code.dart';
import '../../core/widgets/app_bottom_nav.dart';
import '../../core/widgets/app_sheet.dart';
import '../../core/widgets/error_retry_view.dart';
import '../../data/models/models.dart';
import '../family/family_data.dart';
import '../family/widgets/family_widgets.dart';
import '../pet/pet_data.dart';
import '../pet/widgets/pet_profile_view.dart';
import '../recognize/sample_data.dart';
import '../recognize/pet_recognition.dart';
import 'album_data.dart';

/// FIG.23 成长时间轴（相册）。
class AlbumTimelinePage extends ConsumerStatefulWidget {
  const AlbumTimelinePage({super.key});

  @override
  ConsumerState<AlbumTimelinePage> createState() => _AlbumTimelinePageState();
}

class _AlbumTimelinePageState extends ConsumerState<AlbumTimelinePage> {
  String _tab = 'all';
  bool _uploading = false;
  final ScrollController _scroll = ScrollController();
  int? _petId;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_maybeLoadMore);
  }

  @override
  void dispose() {
    _scroll.removeListener(_maybeLoadMore);
    _scroll.dispose();
    super.dispose();
  }

  void _maybeLoadMore() {
    final petId = _petId;
    if (petId == null || _tab == 'samples' || !_scroll.hasClients) return;
    if (_scroll.position.extentAfter > 240) return;
    final current = ref.read(photoTimelineProvider(petId)).valueOrNull;
    if (current == null || !current.hasMore || current.loadMoreError != null) {
      return;
    }
    ref.read(photoTimelineProvider(petId).notifier).loadMore();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final petId = _petIdOf(context);
    if (petId == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final notifier = ref.read(currentPetIdProvider.notifier);
      if (notifier.state != petId) notifier.state = petId;
    });
  }

  @override
  Widget build(BuildContext context) {
    final petId = _petIdOf(context);
    if (petId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('成长时间轴')),
        body: const Center(child: Text('宠物不存在或已删除')),
      );
    }
    _petId = petId;
    final timeline = ref.watch(photoTimelineProvider(petId));
    final samples = ref.watch(sampleListProvider(petId));
    final overview = ref.watch(familyOverviewProvider).valueOrNull;
    final myUserId = ref.watch(sessionControllerProvider).state.userId;
    String? petName;
    for (final pet in overview?.pets ?? const <Pet>[]) {
      if (pet.id == petId) petName = pet.name;
    }

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: <Widget>[
            const Text('成长时间轴'),
            if (petName != null) ...<Widget>[
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                child: Text(
                  petName,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: AppFontSize.body,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: <Widget>[
          IconButton(
            key: const Key('album-upload'),
            tooltip: '上传照片',
            icon: Icon(
              _uploading ? Icons.hourglass_top : Icons.add_a_photo_outlined,
            ),
            onPressed: _uploading ? null : () => _startUpload(petId),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: timeline.when(
        data: (state) => _buildBody(
          petId: petId,
          state: state,
          samples: samples,
          myUserId: myUserId,
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _errorBody(error, petId),
      ),
      bottomNavigationBar: AppBottomNav(current: AppTab.album, petId: petId),
    );
  }

  Widget _errorBody(Object error, int petId) {
    final apiError = error is ApiException ? error : null;
    if (apiError?.code == ErrorCode.petNotFound) {
      return const Center(child: Text('宠物不存在或已删除'));
    }
    return ErrorRetryView(
      message: apiError?.userMessage ?? '加载相册失败，请稍后重试',
      onRetry: () => ref.invalidate(photoTimelineProvider(petId)),
    );
  }

  Widget _buildBody({
    required int petId,
    required AlbumTimelineState state,
    required AsyncValue<SamplePage> samples,
    required int? myUserId,
  }) {
    final samplePage = samples.valueOrNull;
    final mine = state.photos
        .where((photo) => myUserId != null && photo.createdBy == myUserId)
        .toList();
    final filtered = _tab == 'mine' ? mine : state.photos;
    final groups = <String, List<Photo>>{};
    if (_tab != 'samples') {
      for (final photo in filtered) {
        groups
            .putIfAbsent(albumMonthKey(photo.shotDate), () => <Photo>[])
            .add(photo);
      }
    }
    final range = albumRangeLabel(state.photos);
    final pending = ref.watch(pendingUploadProvider);
    final countOfTab = switch (_tab) {
      'samples' => samplePage?.total ?? 0,
      'mine' => mine.length,
      _ => state.total,
    };
    final minePartial = state.hasMore;

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(photoTimelineProvider(petId));
        ref.invalidate(sampleListProvider(petId));
        await ref.read(photoTimelineProvider(petId).future);
      },
      child: ListView(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: AppSpacing.xl),
        children: <Widget>[
          if (pending != null)
            _PendingUploadBanner(
              message: pending.errorMessage ?? '文件过大或格式不支持',
              onRetry: () => context.push('/upload/failed'),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    switch (_tab) {
                      'samples' => '与样本页一致 · 共 ${samplePage?.total ?? 0} 张',
                      _ => state.photos.isEmpty
                          ? '还没有照片'
                          : '按拍摄日期降序 · $range',
                    },
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: AppColors.textMuted),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Text(
                    '共 $countOfTab 张',
                    style: const TextStyle(
                      fontSize: AppFontSize.caption,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          _AlbumTabs(
            tab: _tab,
            total: state.total,
            samples: samplePage?.total ?? 0,
            mine: mine.length,
            minePartial: minePartial,
            onChanged: (value) => setState(() => _tab = value),
          ),
          if (_tab == 'mine' && minePartial)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: Text(
                '基于已加载 ${state.photos.length} / 共 ${state.total} 张',
                key: const Key('album-mine-based-on-loaded'),
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppColors.textMuted),
              ),
            ),
          if (_tab == 'samples')
            _buildSamples(petId, samples)
          else if (filtered.isEmpty)
            _emptyBox(
              switch (_tab) {
                'mine' => '还没有你上传的照片',
                _ => '相册还是空的，点击右上角上传第一张照片',
              },
            )
          else
            for (final entry in groups.entries)
              _MonthSection(
                label: albumMonthLabel(entry.value.first.shotDate),
                photos: entry.value,
                onTap: (photo) => context.push('/photos/${photo.id}'),
              ),
          if (_tab != 'samples') _buildFooter(petId, state),
        ],
      ),
    );
  }

  Widget _emptyBox(String message) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xxl,
      ),
      child: Column(
        children: <Widget>[
          const Icon(
            Icons.photo_library_outlined,
            size: 44,
            color: AppColors.textMuted,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            message,
            key: const Key('album-empty'),
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildSamples(int petId, AsyncValue<SamplePage> samples) {
    return samples.when(
      data: (page) {
        if (page.list.isEmpty) return _emptyBox('还没有参考样本');
        return _SampleSection(
          samples: page.list,
          onTap: (sample) => context.push('/photos/${sample.photoId}'),
        );
      },
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) {
        final apiError = error is ApiException ? error : null;
        return Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.lg,
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  apiError?.userMessage ?? '加载参考样本失败，请稍后重试',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: AppColors.textMuted),
                ),
              ),
              TextButton(
                key: const Key('album-samples-retry'),
                onPressed: () => ref.invalidate(sampleListProvider(petId)),
                child: const Text('重试'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFooter(int petId, AlbumTimelineState state) {
    if (state.photos.isEmpty) return const SizedBox.shrink();
    if (!state.hasMore) {
      return Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Center(
          child: Text(
            '已全部加载 · 共 ${state.total} 张',
            key: const Key('album-all-loaded'),
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: AppColors.textMuted),
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Center(
        child: state.loadingMore
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : TextButton(
                key: const Key('album-load-more'),
                onPressed: () => ref
                    .read(photoTimelineProvider(petId).notifier)
                    .loadMore(),
                child: Text(state.loadMoreError ?? '加载更多'),
              ),
      ),
    );
  }

  Future<void> _startUpload(int petId) async {
    final existing = ref.read(pendingUploadProvider);
    if (existing != null) {
      final choice = await showDialog<_PendingConflictAction>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          key: const Key('upload-pending-conflict'),
          title: const Text('尚有未完成的上传'),
          content: Text(
            '上次「${existing.fileName}」还没有保存成功。先处理它，或放弃后再选新照片。',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext)
                  .pop(_PendingConflictAction.cancel),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext)
                  .pop(_PendingConflictAction.resolve),
              child: const Text('去处理'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext)
                  .pop(_PendingConflictAction.discard),
              child: const Text('放弃并继续'),
            ),
          ],
        ),
      );
      if (!mounted) return;
      switch (choice) {
        case null:
        case _PendingConflictAction.cancel:
          return;
        case _PendingConflictAction.resolve:
          context.push('/upload/failed');
          return;
        case _PendingConflictAction.discard:
          await ref.read(uploadFileStoreProvider).discard(existing.stagedPath);
          ref.read(pendingUploadProvider.notifier).clear();
      }
    }
    final overview = ref.read(familyOverviewProvider).valueOrNull;
    final pets = overview?.pets ?? <Pet>[];
    if (pets.isEmpty) {
      _toast('暂无可归属的宠物');
      return;
    }
    setState(() => _uploading = true);
    try {
      final picked = await ref.read(galleryPickerProvider).pick();
      if (!mounted) return;
      if (picked == null) return;
      const allowed = <String>{'jpg', 'jpeg', 'png', 'heic'};
      if (!allowed.contains(picked.extension) ||
          picked.sizeBytes > 10 * 1024 * 1024) {
        _toast('文件过大或格式不支持');
        return;
      }
      final staged = await ref.read(uploadFileStoreProvider).stage(picked);
      if (!mounted) return;
      var defaultPet = pets.first;
      for (final pet in pets) {
        if (pet.id == petId) {
          defaultPet = pet;
          break;
        }
      }
      final draft = PendingUpload(
        stagedPath: staged,
        fileName: picked.fileName,
        sizeBytes: picked.sizeBytes,
        petId: defaultPet.id,
        petName: defaultPet.name,
        shotDate: DateTime.now(),
        description: '',
        clientRequestId: newClientRequestId(),
      );
      final confirmed = await showAppSheet<PendingUpload>(
        context,
        _UploadConfirmSheet(draft: draft, pets: pets),
      );
      if (!mounted) return;
      if (confirmed == null) {
        await ref.read(uploadFileStoreProvider).discard(staged);
        return;
      }
      final result = await ref.read(photoRepositoryProvider).upload(
            filePath: confirmed.stagedPath,
            petId: confirmed.petId,
            shotDate: confirmed.shotDate,
            clientRequestId: confirmed.clientRequestId,
            description: confirmed.description.isEmpty
                ? null
                : confirmed.description,
          );
      if (!mounted) return;
      final error = result.error;
      if (error != null) {
        ref
            .read(pendingUploadProvider.notifier)
            .set(confirmed.copyWith(errorMessage: error.userMessage));
        context.push('/upload/failed');
        return;
      }
      await ref.read(uploadFileStoreProvider).discard(confirmed.stagedPath);
      if (!mounted) return;
      ref.invalidate(photoTimelineProvider(confirmed.petId));
      ref.invalidate(petDetailProvider(confirmed.petId));
      _toast('照片已上传');
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  void _toast(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }
}

enum _PendingConflictAction { cancel, resolve, discard }

int? _petIdOf(BuildContext context) =>
    int.tryParse(GoRouterState.of(context).pathParameters['petId'] ?? '');

int? _photoIdOf(BuildContext context) =>
    int.tryParse(GoRouterState.of(context).pathParameters['photoId'] ?? '');

void _toastOn(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}

class _AlbumTabs extends StatelessWidget {
  const _AlbumTabs({
    required this.tab,
    required this.total,
    required this.samples,
    required this.mine,
    required this.minePartial,
    required this.onChanged,
  });

  final String tab;
  final int total;
  final int samples;
  final int mine;
  final bool minePartial;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      child: Row(
        children: <Widget>[
          _TabChip(
            id: 'all',
            label: '全部 $total',
            selected: tab == 'all',
            onTap: () => onChanged('all'),
          ),
          const SizedBox(width: AppSpacing.sm),
          _TabChip(
            id: 'samples',
            label: '参考样本 $samples',
            selected: tab == 'samples',
            onTap: () => onChanged('samples'),
          ),
          const SizedBox(width: AppSpacing.sm),
          _TabChip(
            id: 'mine',
            label: '我上传 $mine${minePartial ? '+' : ''}',
            selected: tab == 'mine',
            onTap: () => onChanged('mine'),
          ),
        ],
      ),
    );
  }
}

class _TabChip extends StatelessWidget {
  const _TabChip({
    required this.id,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String id;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: Key('album-tab-$id'),
      borderRadius: BorderRadius.circular(AppRadius.sm),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.divider,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: AppFontSize.caption,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? AppColors.onPrimary : AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}

class _SampleSection extends StatelessWidget {
  const _SampleSection({required this.samples, required this.onTap});

  final List<PetSample> samples;
  final void Function(PetSample sample) onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                '参考样本',
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                '${samples.length} 张',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppColors.textMuted),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppSpacing.sm,
            crossAxisSpacing: AppSpacing.sm,
            children: <Widget>[
              for (var i = 0; i < samples.length; i++)
                _AlbumSampleTile(
                  sample: samples[i],
                  index: i + 1,
                  onTap: () => onTap(samples[i]),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AlbumSampleTile extends StatelessWidget {
  const _AlbumSampleTile({
    required this.sample,
    required this.index,
    required this.onTap,
  });

  final PetSample sample;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: Key('album-photo-${sample.photoId}'),
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            PhotoImage(path: sample.thumbUrl ?? sample.url),
            Positioned(
              left: 6,
              bottom: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: AppColors.text.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'S-${index.toString().padLeft(2, '0')}',
                  style: const TextStyle(
                    fontSize: 10,
                    letterSpacing: 0.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthSection extends StatelessWidget {
  const _MonthSection({
    required this.label,
    required this.photos,
    required this.onTap,
  });

  final String label;
  final List<Photo> photos;
  final void Function(Photo photo) onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                label,
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                '${photos.length} 张',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppColors.textMuted),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppSpacing.sm,
            crossAxisSpacing: AppSpacing.sm,
            children: <Widget>[
              for (final photo in photos)
                _AlbumTile(photo: photo, onTap: () => onTap(photo)),
            ],
          ),
        ],
      ),
    );
  }
}

class _AlbumTile extends StatelessWidget {
  const _AlbumTile({required this.photo, required this.onTap});

  final Photo photo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: Key('album-photo-${photo.id}'),
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            PhotoImage(path: photo.thumbUrl ?? photo.url),
            Positioned(
              left: 6,
              bottom: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: AppColors.text.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  albumDayBadge(photo.shotDate),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            if (photo.isSample)
              Positioned(
                top: 6,
                left: 6,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: AppColors.success,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    '样本',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 本地文件预览；Widget 测试与损坏文件都走同一兜底。
class _LocalImage extends StatelessWidget {
  const _LocalImage({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    return Image.file(
      File(path),
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Container(
        color: AppColors.primarySoft,
        alignment: Alignment.center,
        child: const Icon(
          Icons.pets_rounded,
          size: 28,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

class _PendingUploadBanner extends StatelessWidget {
  const _PendingUploadBanner({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      key: const Key('album-pending-banner'),
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        0,
      ),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.xs,
        AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: <Widget>[
          const Icon(
            Icons.cloud_off_rounded,
            size: 20,
            color: AppColors.danger,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '上次上传没有完成',
                  style: textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                Text(
                  message,
                  style: textTheme.bodySmall
                      ?.copyWith(color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          TextButton(
            key: const Key('album-pending-retry'),
            onPressed: onRetry,
            child: const Text('去重试'),
          ),
        ],
      ),
    );
  }
}

class _UploadConfirmSheet extends ConsumerStatefulWidget {
  const _UploadConfirmSheet({required this.draft, required this.pets});

  final PendingUpload draft;
  final List<Pet> pets;

  @override
  ConsumerState<_UploadConfirmSheet> createState() => _UploadConfirmSheetState();
}

class _UploadConfirmSheetState extends ConsumerState<_UploadConfirmSheet> {
  final TextEditingController _description = TextEditingController();
  late DateTime _shotDate = widget.draft.shotDate;
  late int _petId = widget.draft.petId;
  RecognitionResult? _recognition;
  bool _recognizing = false;

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _shotDate,
      firstDate: DateTime(1990),
      lastDate: now,
      helpText: '选择拍摄日期',
      cancelText: '取消',
      confirmText: '确定',
    );
    if (picked != null && mounted) setState(() => _shotDate = picked);
  }

  Future<void> _recognize() async {
    setState(() {
      _recognizing = true;
      _recognition = null;
    });
    final config = ref.read(recognizeConfigProvider).valueOrNull;
    final result = await ref.read(petRecognitionProvider).suggest(
      widget.draft.stagedPath,
      widget.pets,
      config: config,
    );
    if (!mounted) return;
    setState(() {
      _recognizing = false;
      _recognition = result;
    });
  }

  void _submit() {
    final pet = widget.pets.firstWhere(
      (item) => item.id == _petId,
      orElse: () => widget.pets.first,
    );
    Navigator.of(context).pop(
      PendingUpload(
        stagedPath: widget.draft.stagedPath,
        fileName: widget.draft.fileName,
        sizeBytes: widget.draft.sizeBytes,
        petId: pet.id,
        petName: pet.name,
        shotDate: _shotDate,
        description: _description.text.trim(),
        clientRequestId: widget.draft.clientRequestId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    ref.watch(recognizeConfigProvider);
    final recognition = _recognition;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          '上传照片',
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: AppSpacing.md),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: SizedBox(
            height: 140,
            child: _LocalImage(path: widget.draft.stagedPath),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          '${widget.draft.fileName} · ${formatFileSize(widget.draft.sizeBytes)}',
          style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
        ),
        TextButton.icon(
          key: const Key('upload-ai-recognize'),
          onPressed: _recognizing ? null : _recognize,
          icon: const Icon(Icons.auto_awesome_outlined, size: 18),
          label: Text(_recognizing ? '正在本机识别…' : 'AI 识别归属'),
        ),
        if (recognition != null) ...<Widget>[
          Text(recognition.message, key: const Key('upload-ai-result')),
          if (recognition.pet != null)
            TextButton(
              key: const Key('upload-ai-accept'),
              onPressed: () => setState(() {
                _petId = recognition.pet!.id;
                _recognition = null;
              }),
              child: const Text('使用识别建议'),
            ),
        ],
        const SizedBox(height: AppSpacing.md),
        Text('归属宠物', style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted)),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.sm,
          children: <Widget>[
            for (final pet in widget.pets)
              ChoiceChip(
                key: Key('upload-pet-${pet.id}'),
                label: Text(pet.name),
                selected: _petId == pet.id,
                onSelected: (_) => setState(() => _petId = pet.id),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: InkWell(
            key: const Key('upload-date'),
            borderRadius: BorderRadius.circular(AppRadius.md),
            onTap: _pickDate,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              child: Row(
                children: <Widget>[
                  Text('拍摄日期', style: textTheme.bodyLarge),
                  const Spacer(),
                  Text(
                    albumDateLabel(_shotDate),
                    style: textTheme.bodyMedium
                        ?.copyWith(color: AppColors.textMuted),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 18,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          key: const Key('upload-description'),
          controller: _description,
          maxLength: 300,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: '描述 · 选填',
            hintText: '例如：第一次学会握手',
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '日期与描述上传后可再修改；失败重试不会重复上传。',
          style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
        ),
        const SizedBox(height: AppSpacing.lg),
        FilledButton(
          key: const Key('upload-submit'),
          onPressed: _submit,
          child: const Text('上传'),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextButton(
          key: const Key('upload-cancel'),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
      ],
    );
  }
}

/// FIG.24 照片大图 · 详情。
class PhotoDetailPage extends ConsumerStatefulWidget {
  const PhotoDetailPage({super.key});

  @override
  ConsumerState<PhotoDetailPage> createState() => _PhotoDetailPageState();
}

class _PhotoDetailPageState extends ConsumerState<PhotoDetailPage> {
  bool _missingNotified = false;

  @override
  Widget build(BuildContext context) {
    final photoId = _photoIdOf(context);
    if (photoId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('照片详情')),
        body: const Center(child: Text('照片不存在或已删除')),
      );
    }
    final detail = ref.watch(photoDetailProvider(photoId));
    final isAdmin = ref.watch(familyOverviewProvider).valueOrNull?.isAdmin ??
        false;
    final myUserId = ref.watch(sessionControllerProvider).state.userId;

    ref.listen<AsyncValue<Photo>>(photoDetailProvider(photoId), (previous, next) {
      final error = next.error;
      if (error is ApiException &&
          error.code == ErrorCode.photoNotFound &&
          !_missingNotified) {
        _missingNotified = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          _toastOn(context, '照片不存在或已删除');
          if (context.canPop()) context.pop();
        });
      }
    });

    return Scaffold(
      backgroundColor: AppColors.text,
      appBar: AppBar(
        backgroundColor: AppColors.text,
        foregroundColor: Colors.white,
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: AppFontSize.subtitle,
          fontWeight: FontWeight.w600,
        ),
        title: Text('照片 #$photoId'),
      ),
      body: detail.when(
        data: (photo) => Column(
          children: <Widget>[
            Expanded(
              child: InteractiveViewer(
                maxScale: 4,
                child: Center(
                  child: PhotoImage(path: photo.url, fit: BoxFit.contain),
                ),
              ),
            ),
            _PhotoInfoPanel(
              photo: photo,
              canEdit: isAdmin || photo.createdBy == myUserId,
            ),
          ],
        ),
        loading: () => const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
        error: (error, _) {
          final apiError = error is ApiException ? error : null;
          if (apiError?.code == ErrorCode.photoNotFound) {
            return const Center(
              child: Text('照片不存在或已删除', style: TextStyle(color: Colors.white)),
            );
          }
          return Center(
            child: Text(
              apiError?.userMessage ?? '加载照片失败，请稍后重试',
              style: const TextStyle(color: Colors.white),
            ),
          );
        },
      ),
    );
  }
}

class _PhotoInfoPanel extends StatelessWidget {
  const _PhotoInfoPanel({required this.photo, required this.canEdit});

  final Photo photo;
  final bool canEdit;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final dimensions = (photo.width != null && photo.height != null)
        ? '${photo.width}×${photo.height}'
        : '未记录';
    return Container(
      width: double.infinity,
      color: AppColors.background,
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Text(
                    albumDateLabel(photo.shotDate),
                    style: textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  if (photo.isSample)
                    Container(
                      key: const Key('photo-detail-sample'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.success,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: const Text(
                        '参考样本',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              InfoRow(label: '所属宠物', value: photo.petName ?? '宠物 #${photo.petId}'),
              const SizedBox(height: AppSpacing.sm),
              InfoRow(label: '尺寸', value: dimensions),
              const SizedBox(height: AppSpacing.sm),
              InfoRow(label: '大小', value: formatFileSize(photo.sizeBytes)),
              const SizedBox(height: AppSpacing.sm),
              InfoRow(
                label: '描述',
                value: (photo.description ?? '').isEmpty
                    ? '无'
                    : photo.description!,
              ),
              const SizedBox(height: AppSpacing.sm),
              InfoRow(
                label: '上传者',
                value: photo.createdByActive
                    ? photo.createdByName
                    : '${photo.createdByName}（已移出成员）',
              ),
              const SizedBox(height: AppSpacing.sm),
              InfoRow(label: '上传时间', value: formatMinute(photo.createdAt)),
              const SizedBox(height: AppSpacing.lg),
              if (canEdit)
                Row(
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton(
                        key: const Key('photo-detail-edit'),
                        onPressed: () =>
                            context.push('/photos/${photo.id}/edit'),
                        child: const Text('编辑'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: FilledButton(
                        key: const Key('photo-detail-delete'),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.danger,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () =>
                            context.push('/photos/${photo.id}/delete'),
                        child: const Text('删除'),
                      ),
                    ),
                  ],
                )
              else
                Text(
                  '仅上传者或管理员可编辑、删除这张照片。',
                  style: textTheme.bodySmall
                      ?.copyWith(color: AppColors.textMuted),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// FIG.25 编辑照片。
class PhotoEditPage extends ConsumerWidget {
  const PhotoEditPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photoId = _photoIdOf(context);
    if (photoId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('编辑照片')),
        body: const Center(child: Text('照片不存在或已删除')),
      );
    }
    final detail = ref.watch(photoDetailProvider(photoId));
    final pets = ref.watch(familyOverviewProvider).valueOrNull?.pets ?? <Pet>[];

    return Scaffold(
      appBar: AppBar(title: const Text('编辑照片')),
      body: detail.when(
        data: (photo) => _PhotoEditForm(photo: photo, pets: pets),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) {
          final apiError = error is ApiException ? error : null;
          if (apiError?.code == ErrorCode.photoNotFound) {
            return const Center(child: Text('照片不存在或已删除'));
          }
          return ErrorRetryView(
            message: apiError?.userMessage ?? '加载照片失败，请稍后重试',
            onRetry: () => ref.invalidate(photoDetailProvider(photoId)),
          );
        },
      ),
    );
  }
}

class _PhotoEditForm extends ConsumerStatefulWidget {
  const _PhotoEditForm({required this.photo, required this.pets});

  final Photo photo;
  final List<Pet> pets;

  @override
  ConsumerState<_PhotoEditForm> createState() => _PhotoEditFormState();
}

class _PhotoEditFormState extends ConsumerState<_PhotoEditForm> {
  late final TextEditingController _description =
      TextEditingController(text: widget.photo.description ?? '');
  late DateTime _shotDate = widget.photo.shotDate;
  late int _petId = widget.photo.petId;
  bool _saving = false;

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  bool get _petChanged => _petId != widget.photo.petId;

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _shotDate,
      firstDate: DateTime(1990),
      lastDate: now,
      helpText: '选择拍摄日期',
      cancelText: '取消',
      confirmText: '确定',
    );
    if (picked != null && mounted) setState(() => _shotDate = picked);
  }

  Future<void> _save() async {
    final photo = widget.photo;
    final trimmed = _description.text.trim();
    final changes = <String, dynamic>{};
    if (!_sameDay(_shotDate, photo.shotDate)) {
      changes['shotDate'] =
          '${_shotDate.year.toString().padLeft(4, '0')}-'
          '${_shotDate.month.toString().padLeft(2, '0')}-'
          '${_shotDate.day.toString().padLeft(2, '0')}';
    }
    if (trimmed != (photo.description ?? '')) {
      changes['description'] = trimmed;
    }
    if (_petChanged) changes['petId'] = _petId;
    if (changes.isEmpty) {
      _toastOn(context, '未修改任何内容');
      return;
    }
    if (photo.isSample && _petChanged) {
      _showSampleBlockedDialog();
      return;
    }
    setState(() => _saving = true);
    final result = await ref.read(photoRepositoryProvider).update(photo.id, changes);
    if (!mounted) return;
    setState(() => _saving = false);
    final error = result.error;
    if (error != null) {
      if (error.code == ErrorCode.photoLinkedSample) {
        _showSampleBlockedDialog();
      } else if (error.code == ErrorCode.forbidden) {
        _toastOn(context, '仅上传者或管理员可编辑这张照片');
      } else {
        _toastOn(context, error.userMessage);
      }
      return;
    }
    final updated = result.requireData();
    ref.invalidate(photoDetailProvider(photo.id));
    ref.invalidate(photoTimelineProvider(photo.petId));
    ref.invalidate(petDetailProvider(photo.petId));
    if (photo.petId != updated.petId) {
      ref.invalidate(photoTimelineProvider(updated.petId));
      ref.invalidate(petDetailProvider(updated.petId));
    }
    _toastOn(context, '照片已更新');
    if (!mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/photos/${photo.id}');
    }
  }

  void _showSampleBlockedDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('照片已关联参考样本'),
        content: const Text(
          '修改归属前，请先在样本页解除这张照片的样本关联；否则照片不会被移动。',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('知道了'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.push('/pets/${widget.photo.petId}/samples');
            },
            child: const Text('去样本页'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final photo = widget.photo;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: <Widget>[
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: SizedBox(
            height: 200,
            child: PhotoImage(path: photo.url),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          '照片 #${photo.id}',
          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: AppSpacing.lg),
        Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: InkWell(
            key: const Key('edit-date'),
            borderRadius: BorderRadius.circular(AppRadius.md),
            onTap: _pickDate,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              child: Row(
                children: <Widget>[
                  Text('拍摄日期', style: textTheme.bodyLarge),
                  const Spacer(),
                  Text(
                    albumDateLabel(_shotDate),
                    style: textTheme.bodyMedium
                        ?.copyWith(color: AppColors.textMuted),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 18,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          key: const Key('edit-description'),
          controller: _description,
          maxLength: 300,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: '描述 · 选填',
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '归属宠物',
          style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.sm,
          children: <Widget>[
            for (final pet in widget.pets)
              ChoiceChip(
                key: Key('edit-pet-${pet.id}'),
                label: Text(pet.name),
                selected: _petId == pet.id,
                onSelected: (_) => setState(() => _petId = pet.id),
              ),
          ],
        ),
        if (photo.isSample) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    _petChanged
                        ? '这张照片是参考样本，需先在样本页解除关联才能改归属。'
                        : '这张照片是参考样本；如要改归属，请先在样本页解除关联。',
                    key: const Key('edit-sample-warning'),
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.text,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        FilledButton(
          key: const Key('edit-save'),
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('保存修改'),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextButton(
          key: const Key('edit-cancel'),
          onPressed: _saving ? null : () => context.pop(),
          child: const Text('取消'),
        ),
      ],
    );
  }
}

/// FIG.26 删除照片确认。
class PhotoDeletePage extends ConsumerStatefulWidget {
  const PhotoDeletePage({super.key});

  @override
  ConsumerState<PhotoDeletePage> createState() => _PhotoDeletePageState();
}

class _PhotoDeletePageState extends ConsumerState<PhotoDeletePage> {
  bool _deleting = false;

  @override
  Widget build(BuildContext context) {
    final photoId = _photoIdOf(context);
    if (photoId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('删除照片')),
        body: const Center(child: Text('照片不存在或已删除')),
      );
    }
    final detail = ref.watch(photoDetailProvider(photoId));
    final isAdmin = ref.watch(familyOverviewProvider).valueOrNull?.isAdmin ??
        false;
    final myUserId = ref.watch(sessionControllerProvider).state.userId;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: detail.when(
        data: (photo) {
          final canEdit = isAdmin || photo.createdBy == myUserId;
          return Stack(
            fit: StackFit.expand,
            children: <Widget>[
              ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                child: PhotoImage(path: photo.url),
              ),
              const ColoredBox(color: Color(0x99000000)),
              SafeArea(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: _DeleteCard(
                      photo: photo,
                      canEdit: canEdit,
                      deleting: _deleting,
                      onCancel: () => context.canPop()
                          ? context.pop()
                          : context.go('/photos/${photo.id}'),
                      onDelete: () => _delete(photo),
                      onGotoSamples: () =>
                          context.push('/pets/${photo.petId}/samples'),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) {
          final apiError = error is ApiException ? error : null;
          return Center(
            child: Text(
              apiError?.code == ErrorCode.photoNotFound
                  ? '照片不存在或已删除'
                  : apiError?.userMessage ?? '加载照片失败，请稍后重试',
            ),
          );
        },
      ),
    );
  }

  Future<void> _delete(Photo photo) async {
    if (_deleting) return;
    setState(() => _deleting = true);
    final result = await ref.read(photoRepositoryProvider).delete(photo.id);
    if (!mounted) return;
    setState(() => _deleting = false);
    final error = result.error;
    if (error != null) {
      if (error.code == ErrorCode.photoLinkedSample) {
        _toastOn(context, '照片已关联参考样本，请先解除');
      } else if (error.code == ErrorCode.forbidden) {
        _toastOn(context, '仅上传者或管理员可删除这张照片');
      } else {
        _toastOn(context, error.userMessage);
      }
      return;
    }
    ref.invalidate(photoTimelineProvider(photo.petId));
    ref.invalidate(petDetailProvider(photo.petId));
    ref.invalidate(photoDetailProvider(photo.id));
    _toastOn(context, '照片已删除');
    context.go('/pets/${photo.petId}/photos');
  }
}

class _DeleteCard extends StatelessWidget {
  const _DeleteCard({
    required this.photo,
    required this.canEdit,
    required this.deleting,
    required this.onCancel,
    required this.onDelete,
    required this.onGotoSamples,
  });

  final Photo photo;
  final bool canEdit;
  final bool deleting;
  final VoidCallback onCancel;
  final VoidCallback onDelete;
  final VoidCallback onGotoSamples;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final blocked = !canEdit || photo.isSample;
    return Material(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Icon(
              blocked ? Icons.link_rounded : Icons.delete_outline_rounded,
              size: 36,
              color: blocked ? AppColors.primary : AppColors.danger,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              !canEdit
                  ? '你没有操作权限'
                  : photo.isSample
                      ? '这张照片已关联参考样本'
                      : '删除这张照片？',
              textAlign: TextAlign.center,
              style: textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              !canEdit
                  ? '仅上传者或管理员可以删除这张照片。'
                  : photo.isSample
                      ? '请先在样本页解除关联，再回来删除；否则会返回 50003。'
                      : '删除后无法恢复，照片会同时从相册中移除。',
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(
                color: AppColors.textMuted,
                height: 1.5,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (blocked && photo.isSample && canEdit) ...<Widget>[
              FilledButton(
                key: const Key('photo-goto-samples'),
                onPressed: onGotoSamples,
                child: const Text('去样本页'),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            if (!blocked) ...<Widget>[
              FilledButton(
                key: const Key('photo-confirm-delete'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.danger,
                  foregroundColor: Colors.white,
                ),
                onPressed: deleting ? null : onDelete,
                child: deleting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('确认删除'),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            TextButton(
              key: const Key('photo-cancel-delete'),
              onPressed: deleting ? null : onCancel,
              child: const Text('取消'),
            ),
          ],
        ),
      ),
    );
  }
}

/// FIG.27 上传失败 · 重试。
class UploadFailedPage extends ConsumerStatefulWidget {
  const UploadFailedPage({super.key});

  @override
  ConsumerState<UploadFailedPage> createState() => _UploadFailedPageState();
}

class _UploadFailedPageState extends ConsumerState<UploadFailedPage> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final pending = ref.watch(pendingUploadProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('上传失败')),
      body: pending == null
          ? _buildEmpty(context)
          : _buildPending(context, pending),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(
              Icons.cloud_done_outlined,
              size: 44,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              '没有待重试的上传',
              key: const Key('upload-failed-empty'),
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppColors.textMuted),
            ),
            const SizedBox(height: AppSpacing.lg),
            OutlinedButton(
              onPressed: () => context.go('/pets'),
              child: const Text('返回家庭空间'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPending(BuildContext context, PendingUpload pending) {
    final textTheme = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Icon(
                Icons.cloud_off_rounded,
                size: 22,
                color: AppColors.danger,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '上次上传没有完成',
                      style: textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      pending.errorMessage ?? '文件过大或格式不支持',
                      key: const Key('upload-failed-reason'),
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.text,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: SizedBox(
            height: 180,
            child: _LocalImage(path: pending.stagedPath),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        SectionCard(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              InfoRow(
                label: '文件',
                value:
                    '${pending.fileName} · ${formatFileSize(pending.sizeBytes)}',
              ),
              const SizedBox(height: AppSpacing.sm),
              InfoRow(label: '归属宠物', value: pending.petName),
              const SizedBox(height: AppSpacing.sm),
              InfoRow(
                label: '拍摄日期',
                value: albumDateLabel(pending.shotDate),
              ),
              const SizedBox(height: AppSpacing.sm),
              InfoRow(
                label: '描述',
                value: pending.description.isEmpty
                    ? '未填写'
                    : pending.description,
              ),
              const SizedBox(height: AppSpacing.sm),
              InfoRow(label: '请求 ID', value: pending.clientRequestId),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '再次保存会复用同一请求 ID，服务端不会重复创建照片。',
          style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '可重试；若持续失败，请更换照片。',
          key: const Key('upload-failed-hint'),
          style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
        ),
        const SizedBox(height: AppSpacing.lg),
        FilledButton(
          key: const Key('upload-retry'),
          onPressed: _busy ? null : () => _retry(pending),
          child: _busy
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('再次保存'),
        ),
        const SizedBox(height: AppSpacing.sm),
        OutlinedButton(
          key: const Key('upload-discard'),
          onPressed: _busy ? null : () => _discard(pending),
          child: const Text('放弃这次上传'),
        ),
      ],
    );
  }

  Future<void> _retry(PendingUpload pending) async {
    setState(() => _busy = true);
    final result = await ref.read(photoRepositoryProvider).upload(
          filePath: pending.stagedPath,
          petId: pending.petId,
          shotDate: pending.shotDate,
          clientRequestId: pending.clientRequestId,
          description:
              pending.description.isEmpty ? null : pending.description,
        );
    if (!mounted) return;
    setState(() => _busy = false);
    final error = result.error;
    if (error != null) {
      ref.read(pendingUploadProvider.notifier).fail(error.userMessage);
      _toastOn(context, error.userMessage);
      return;
    }
    await ref.read(uploadFileStoreProvider).discard(pending.stagedPath);
    if (!mounted) return;
    ref.read(pendingUploadProvider.notifier).clear();
    ref.invalidate(photoTimelineProvider(pending.petId));
    ref.invalidate(petDetailProvider(pending.petId));
    _toastOn(context, '照片已上传');
    context.go('/pets/${pending.petId}/photos');
  }

  Future<void> _discard(PendingUpload pending) async {
    setState(() => _busy = true);
    await ref.read(uploadFileStoreProvider).discard(pending.stagedPath);
    if (!mounted) return;
    setState(() => _busy = false);
    ref.read(pendingUploadProvider.notifier).clear();
    context.go('/pets/${pending.petId}/photos');
  }
}
