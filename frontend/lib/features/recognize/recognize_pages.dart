import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/api_exception.dart';
import '../../core/error_code.dart';
import '../../core/widgets/app_sheet.dart';
import '../../core/widgets/error_retry_view.dart';
import '../../core/widgets/placeholder_page.dart';
import '../../data/models/models.dart';
import '../family/family_data.dart';
import '../family/widgets/family_widgets.dart';
import '../pet/pet_data.dart';
import '../pet/widgets/pet_profile_view.dart';
import 'pet_recognition.dart';
import 'sample_data.dart';

/// FIG.17 参考照片登记 / 管理。
class SampleListPage extends StatelessWidget {
  const SampleListPage({super.key});

  @override
  Widget build(BuildContext context) => const _SamplePageShell();
}

/// FIG.18 样本未达门槛。
/// 与 FIG.17 是同一页面，不足状态由 Pet.recognizable 决定。
class SampleInsufficientPage extends StatelessWidget {
  const SampleInsufficientPage({super.key});

  @override
  Widget build(BuildContext context) => const _SamplePageShell();
}

class _SamplePageShell extends ConsumerStatefulWidget {
  const _SamplePageShell();

  @override
  ConsumerState<_SamplePageShell> createState() => _SamplePageShellState();
}

class _SamplePageShellState extends ConsumerState<_SamplePageShell> {
  bool _goneNotified = false;
  final Set<int> _removing = <int>{};
  final Set<int> _adding = <int>{};

  @override
  Widget build(BuildContext context) {
    final petId =
        int.tryParse(GoRouterState.of(context).pathParameters['petId'] ?? '');
    if (petId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('识别样本')),
        body: const Center(child: Text('宠物不存在或已删除')),
      );
    }

    final detail = ref.watch(petDetailProvider(petId));
    final samples = ref.watch(sampleListProvider(petId));
    final available = ref.watch(availablePhotosProvider(petId));
    final role = ref.watch(familyOverviewProvider).valueOrNull?.current.myRole;
    final myUserId = ref.watch(sessionControllerProvider).state.userId;
    final pet = detail.valueOrNull;

    ref.listen<AsyncValue<Pet>>(petDetailProvider(petId), (previous, next) {
      final error = next.error;
      if (error is ApiException &&
          error.code == ErrorCode.petNotFound &&
          !_goneNotified) {
        _goneNotified = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _petGoneToastAndPop(context);
        });
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: <Widget>[
            const Text('识别样本'),
            if (pet != null) ...<Widget>[
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                child: Text(
                  pet.name,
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
      ),
      body: detail.when(
        data: (value) => samples.when(
          data: (page) => _buildBody(
            petId: petId,
            pet: value,
            page: page,
            available: available,
            isAdmin: role == 'ADMIN',
            myUserId: myUserId,
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => _SampleErrorBody(
            error: error,
            onRetry: () => ref.invalidate(sampleListProvider(petId)),
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _SampleErrorBody(
          error: error,
          onRetry: () => ref.invalidate(petDetailProvider(petId)),
        ),
      ),
    );
  }

  Widget _buildBody({
    required int petId,
    required Pet pet,
    required SamplePage page,
    required AsyncValue<AvailablePhotosState> available,
    required bool isAdmin,
    required int? myUserId,
  }) {
    return RefreshIndicator(
      onRefresh: () => _refresh(petId),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(
          top: AppSpacing.md,
          bottom: AppSpacing.xl,
        ),
        children: <Widget>[
          _CurrentPetCard(
            pet: pet,
            total: page.total,
            min: page.sampleMinCount,
          ),
          if (!pet.recognizable) const _InsufficientNotice(),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  pet.recognizable ? '从该宠物已确认的照片中挑选' : '已登记 ${page.total} 张',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: AppColors.textMuted),
                ),
                const SizedBox(height: AppSpacing.sm),
                _SampleGrid(
                  samples: page.list,
                  isAdmin: isAdmin,
                  myUserId: myUserId,
                  removing: _removing,
                  onRemove: (sample) => _removeSample(petId, sample),
                  onAdd: () => _openPicker(petId),
                ),
              ],
            ),
          ),
          if (!pet.recognizable)
            _AvailablePhotosSection(
              available: available,
              adding: _adding,
              onAdd: (photo) => _addSample(petId, photo),
              onLoadMore: () =>
                  ref.read(availablePhotosProvider(petId).notifier).loadMore(),
              onRetry: () => ref.invalidate(availablePhotosProvider(petId)),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Text(
              pet.recognizable
                  ? '只使用人工确认过的照片做样本；识别结果不会自动加入。'
                  : '照片占画面较小或有多只宠物同框时，不适合作为参考样本。',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textMuted,
                    height: 1.5,
                  ),
            ),
          ),
          if (pet.recognizable) _StatusSection(pet: pet, page: page),
        ],
      ),
    );
  }

  Future<void> _refresh(int petId) async {
    _invalidateSampleData(petId);
    await ref.read(sampleListProvider(petId).future);
  }

  void _invalidateSampleData(int petId) {
    ref.invalidate(sampleListProvider(petId));
    ref.invalidate(petDetailProvider(petId));
    ref.invalidate(availablePhotosProvider(petId));
    ref.invalidate(familyOverviewProvider);
  }

  Future<void> _sampleChanged(int petId) async {
    try {
      await ref.read(petRecognitionProvider).invalidate(petId);
    } on Object catch (error) {
      debugPrint('清理旧识别特征失败：$error');
    }
    if (mounted) _invalidateSampleData(petId);
  }

  Future<void> _removeSample(int petId, PetSample sample) async {
    if (_removing.contains(sample.id)) return;
    setState(() => _removing.add(sample.id));
    final result = await ref.read(sampleRepositoryProvider).remove(sample.id);
    if (!mounted) return;
    setState(() => _removing.remove(sample.id));
    final error = result.error;
    if (error != null) {
      final message = error.code == ErrorCode.forbidden
          ? '仅管理员或创建者可移除'
          : error.userMessage;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
      return;
    }
    await _sampleChanged(petId);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('已移除样本')));
  }

  Future<void> _addSample(int petId, Photo photo) async {
    if (_adding.contains(photo.id)) return;
    setState(() => _adding.add(photo.id));
    final result = await ref.read(sampleRepositoryProvider).add(petId, photo.id);
    if (!mounted) return;
    setState(() => _adding.remove(photo.id));
    final error = result.error;
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.userMessage)));
      return;
    }
    await _sampleChanged(petId);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('已登记为参考样本')));
  }

  Future<void> _openPicker(int petId) async {
    final added = await showAppSheet<bool>(
      context,
      _SamplePickerSheet(petId: petId),
    );
    if (added == true && mounted) {
      await _sampleChanged(petId);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('已登记为参考样本')));
    }
  }
}

void _petGoneToastAndPop(BuildContext context) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('宠物不存在或已删除')),
  );
  if (context.canPop()) context.pop();
}

class _SampleErrorBody extends StatelessWidget {
  const _SampleErrorBody({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final apiError = error is ApiException ? error as ApiException : null;
    if (apiError?.code == ErrorCode.petNotFound) {
      return const Center(child: Text('宠物不存在或已删除'));
    }
    return ErrorRetryView(
      message: apiError?.userMessage ?? '加载参考样本失败，请稍后重试',
      onRetry: onRetry,
    );
  }
}

class _CurrentPetCard extends StatelessWidget {
  const _CurrentPetCard({
    required this.pet,
    required this.total,
    required this.min,
  });

  final Pet pet;
  final int total;
  final int min;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final done = pet.recognizable;
    final missing = (min - total).clamp(0, min <= 0 ? 0 : min);
    final fraction =
        min <= 0 ? 1.0 : (total / min).clamp(0.0, 1.0).toDouble();
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: PhotoImage(
                    path: 'assets/mock/photo_${pet.id % 3 + 1}.png',
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      pet.name,
                      style: textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: 3,
                      children: <Widget>[
                        _CountTag(text: pet.type),
                        if (pet.breed != null && pet.breed!.isNotEmpty)
                          _CountTag(text: pet.breed!),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Container(
                key: const Key('sample-count-badge'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: (done ? AppColors.success : AppColors.primary)
                      .withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Text(
                  '已登记 $total / $min',
                  style: TextStyle(
                    fontSize: AppFontSize.caption,
                    fontWeight: FontWeight.w600,
                    color: done ? AppColors.success : AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: 6,
              backgroundColor: AppColors.divider,
              color: done ? AppColors.success : AppColors.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  done
                      ? '建议 10 张，覆盖不同角度、光线与背景'
                      : '还差 $missing 张达到最低门槛',
                  style: textTheme.bodySmall
                      ?.copyWith(color: AppColors.textMuted),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                done ? '≥ $min 张可用' : '未达门槛',
                style: textTheme.bodySmall?.copyWith(
                  color: done ? AppColors.success : AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CountTag extends StatelessWidget {
  const _CountTag({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: AppColors.divider,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          color: AppColors.textMuted,
        ),
      ),
    );
  }
}

class _InsufficientNotice extends StatelessWidget {
  const _InsufficientNotice();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.divider,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.error_outline_rounded,
                size: 18,
                color: AppColors.danger,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                '样本不足，识别暂停。',
                style: textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '该宠物样本达到最低门槛后才会启用识别；在此之前照片仍可手动选择归属。',
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.text,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _SampleGrid extends StatelessWidget {
  const _SampleGrid({
    required this.samples,
    required this.isAdmin,
    required this.myUserId,
    required this.removing,
    required this.onRemove,
    required this.onAdd,
  });

  final List<PetSample> samples;
  final bool isAdmin;
  final int? myUserId;
  final Set<int> removing;
  final void Function(PetSample sample) onRemove;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: AppSpacing.sm,
      crossAxisSpacing: AppSpacing.sm,
      children: <Widget>[
        for (var i = 0; i < samples.length; i++)
          _SampleTile(
            sample: samples[i],
            index: i + 1,
            canRemove: isAdmin || samples[i].createdBy == myUserId,
            removing: removing.contains(samples[i].id),
            onRemove: () => onRemove(samples[i]),
          ),
        _AddSampleTile(onTap: onAdd),
      ],
    );
  }
}

class _SampleTile extends StatelessWidget {
  const _SampleTile({
    required this.sample,
    required this.index,
    required this.canRemove,
    required this.removing,
    required this.onRemove,
  });

  final PetSample sample;
  final int index;
  final bool canRemove;
  final bool removing;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        Positioned.fill(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: PhotoImage(path: sample.thumbUrl ?? sample.url),
          ),
        ),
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
        if (canRemove)
          Positioned(
            top: 4,
            right: 4,
            child: Material(
              color: AppColors.text.withValues(alpha: 0.5),
              shape: const CircleBorder(),
              child: InkWell(
                key: Key('sample-remove-${sample.id}'),
                customBorder: const CircleBorder(),
                onTap: removing ? null : onRemove,
                child: SizedBox(
                  width: 28,
                  height: 28,
                  child: removing
                      ? const Padding(
                          padding: EdgeInsets.all(8),
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(
                          Icons.close_rounded,
                          size: 16,
                          color: Colors.white,
                        ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _AddSampleTile extends StatelessWidget {
  const _AddSampleTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: const Key('sample-add-tile'),
      borderRadius: BorderRadius.circular(AppRadius.md),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.divider,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: const Center(
          child: Icon(
            Icons.add_rounded,
            size: 28,
            color: AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}

class _AvailablePhotosSection extends StatelessWidget {
  const _AvailablePhotosSection({
    required this.available,
    required this.adding,
    required this.onAdd,
    required this.onLoadMore,
    required this.onRetry,
  });

  final AsyncValue<AvailablePhotosState> available;
  final Set<int> adding;
  final void Function(Photo photo) onAdd;
  final VoidCallback onLoadMore;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            '可选的相册照片',
            style: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
          ),
          const SizedBox(height: AppSpacing.sm),
          available.when(
            data: (state) {
              final photos = state.photos;
              if (photos.isEmpty && !state.hasMore) {
                return Text(
                  '暂无可选照片（相册中的照片都已登记）',
                  key: const Key('sample-no-available'),
                  style: textTheme.bodySmall
                      ?.copyWith(color: AppColors.textMuted),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SizedBox(
                    height: 96,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: photos.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: AppSpacing.sm),
                      itemBuilder: (context, index) {
                        final photo = photos[index];
                        final busy = adding.contains(photo.id);
                        return GestureDetector(
                          key: Key('sample-candidate-${photo.id}'),
                          onTap: busy ? null : () => onAdd(photo),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            child: SizedBox(
                              width: 96,
                              child: Stack(
                                children: <Widget>[
                                  Positioned.fill(
                                    child: PhotoImage(
                                      path: photo.thumbUrl ?? photo.url,
                                    ),
                                  ),
                                  Positioned(
                                    left: 6,
                                    bottom: 6,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 1,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.text
                                            .withValues(alpha: 0.55),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: const Text(
                                        '可选',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (busy)
                                    const Positioned.fill(
                                      child: ColoredBox(
                                        color: Colors.black26,
                                        child: Center(
                                          child: SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  if (state.hasMore || state.loadMoreError != null)
                    state.loadingMore
                        ? const Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: AppSpacing.sm,
                            ),
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        : TextButton(
                            key: const Key('sample-available-more'),
                            onPressed: onLoadMore,
                            child: Text(
                              state.loadMoreError ?? '加载更多可选照片',
                            ),
                          ),
                ],
              );
            },
            loading: () => const SizedBox(
              height: 96,
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
            error: (error, _) => Row(
              children: <Widget>[
                Text(
                  '候选照片加载失败',
                  style:
                      textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                ),
                TextButton(onPressed: onRetry, child: const Text('重试')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusSection extends ConsumerStatefulWidget {
  const _StatusSection({required this.pet, required this.page});

  final Pet pet;
  final SamplePage page;

  @override
  ConsumerState<_StatusSection> createState() => _StatusSectionState();
}

class _StatusSectionState extends ConsumerState<_StatusSection> {
  bool _preparing = false;

  Future<void> _prepare() async {
    setState(() => _preparing = true);
    final recognizer = ref.read(petRecognitionProvider);
    try {
      final current = await ref.read(sampleRepositoryProvider).list(
        widget.pet.id, page: 1, size: 100,
      );
      if (current.error != null) throw current.error!;
      final count = await recognizer.prepare(widget.pet, current.requireData());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('已生成 $count 张参考照的本机特征')),
        );
      }
    } on Object catch (error) {
      debugPrint('生成宠物识别特征失败：$error');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('生成特征失败，请检查网络和参考照后重试。')),
        );
      }
    } finally {
      if (mounted) setState(() => _preparing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final recognizer = ref.watch(petRecognitionProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.sm,
          ),
          child: Text(
            '状态',
            style: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
          ),
        ),
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const InfoRow(label: '模型', value: 'MobileNetV3 Small'),
              const SizedBox(height: AppSpacing.md),
              FutureBuilder<int>(
                future: recognizer.cachedSamples(widget.pet, widget.page),
                builder: (context, snapshot) => InfoRow(
                  label: '本机特征',
                  value: _preparing ? '生成中…' : switch (snapshot.data) {
                    final int count when count > 0 => '已保存 $count 张',
                    _ => '待生成',
                  },
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              FilledButton.icon(
                key: const Key('regenerate-button'),
                onPressed: _preparing ? null : _prepare,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('生成本机特征'),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                '两只宠物都生成本机特征后，可以在上传照片时使用 AI 识别归属。',
                style:
                    textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SamplePickerSheet extends ConsumerStatefulWidget {
  const _SamplePickerSheet({required this.petId});

  final int petId;

  @override
  ConsumerState<_SamplePickerSheet> createState() =>
      _SamplePickerSheetState();
}

class _SamplePickerSheetState extends ConsumerState<_SamplePickerSheet> {
  final Set<int> _busy = <int>{};

  Future<void> _add(Photo photo) async {
    if (_busy.contains(photo.id)) return;
    setState(() => _busy.add(photo.id));
    final result =
        await ref.read(sampleRepositoryProvider).add(widget.petId, photo.id);
    if (!mounted) return;
    final error = result.error;
    if (error != null) {
      setState(() => _busy.remove(photo.id));
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.userMessage)));
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final photos = ref.watch(availablePhotosProvider(widget.petId));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          '从该宠物已确认的照片中挑选',
          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '点击照片即可登记为参考样本。',
          style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
        ),
        const SizedBox(height: AppSpacing.md),
        photos.when(
          data: (state) {
            final list = state.photos;
            if (list.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '暂无可选照片（相册中的照片都已登记）',
                      key: const Key('sample-picker-empty'),
                      style: textTheme.bodySmall
                          ?.copyWith(color: AppColors.textMuted),
                    ),
                    if (state.hasMore || state.loadMoreError != null)
                      TextButton(
                        key: const Key('sample-picker-more'),
                        onPressed: state.loadingMore
                            ? null
                            : () => ref
                                .read(availablePhotosProvider(widget.petId)
                                    .notifier)
                                .loadMore(),
                        child: Text(state.loadMoreError ?? '加载更多可选照片'),
                      ),
                  ],
                ),
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                GridView.count(
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: AppSpacing.sm,
                  crossAxisSpacing: AppSpacing.sm,
                  children: <Widget>[
                    for (final photo in list)
                      _PickerTile(
                        photo: photo,
                        busy: _busy.contains(photo.id),
                        onTap: () => _add(photo),
                      ),
                  ],
                ),
                if (state.hasMore || state.loadMoreError != null)
                  state.loadingMore
                      ? const Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: AppSpacing.sm,
                          ),
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : TextButton(
                          key: const Key('sample-picker-more'),
                          onPressed: () => ref
                              .read(availablePhotosProvider(widget.petId)
                                  .notifier)
                              .loadMore(),
                          child: Text(state.loadMoreError ?? '加载更多可选照片'),
                        ),
              ],
            );
          },
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
            child: Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          ),
          error: (error, _) => Row(
            children: <Widget>[
              Text(
                '候选照片加载失败',
                style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
              ),
              TextButton(
                onPressed: () =>
                    ref.invalidate(availablePhotosProvider(widget.petId)),
                child: const Text('重试'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PickerTile extends StatelessWidget {
  const _PickerTile({
    required this.photo,
    required this.busy,
    required this.onTap,
  });

  final Photo photo;
  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: Key('sample-picker-${photo.id}'),
      onTap: busy ? null : onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Stack(
          children: <Widget>[
            Positioned.fill(
              child: PhotoImage(path: photo.thumbUrl ?? photo.url),
            ),
            Positioned(
              left: 6,
              bottom: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: AppColors.text.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  '可选',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            if (busy)
              const Positioned.fill(
                child: ColoredBox(
                  color: Colors.black26,
                  child: Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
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

class RecognizePickPage extends StatelessWidget {
  const RecognizePickPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderPage(title: '选择照片 · 端侧识别中', fig: 'FIG.19');
  }
}

class RecognizeCropPage extends StatelessWidget {
  const RecognizeCropPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderPage(title: '手动框选主体', fig: 'FIG.20');
  }
}

class RecognizeConfirmPage extends StatelessWidget {
  const RecognizeConfirmPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderPage(title: '识别成功 · 人工确认', fig: 'FIG.21');
  }
}

class RecognizeRejectPage extends StatelessWidget {
  const RecognizeRejectPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderPage(title: '无法确认 · 离线降级', fig: 'FIG.22');
  }
}
