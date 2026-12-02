import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/error_retry_view.dart';
import '../../../data/models/models.dart';
import '../../family/family_data.dart';
import '../../family/widgets/family_widgets.dart';
import '../pet_data.dart';

/// FIG.12 / FIG.15 共用：头图 + 名称 + 标签。
class PetHero extends StatelessWidget {
  const PetHero({super.key, required this.pet, this.readonly = false});

  final Pet pet;
  final bool readonly;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Stack(
          children: <Widget>[
            AspectRatio(
              aspectRatio: 16 / 10,
              child: PhotoImage(
                path: 'assets/mock/photo_${pet.id % 3 + 1}.png',
                fit: BoxFit.cover,
              ),
            ),
            Positioned(
              top: AppSpacing.md,
              right: AppSpacing.md,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: AppColors.text.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Text(
                  petCode(pet.id),
                  style: const TextStyle(
                    fontSize: 11,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                pet.name,
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  _TagChip(text: pet.type),
                  if (pet.breed != null && pet.breed!.isNotEmpty)
                    _TagChip(text: pet.breed!),
                  RecognizeBadge(recognizable: pet.recognizable),
                  if (readonly) const _ReadonlyTag(),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.divider,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: AppFontSize.caption,
          color: AppColors.textMuted,
        ),
      ),
    );
  }
}

class _ReadonlyTag extends StatelessWidget {
  const _ReadonlyTag();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.divider,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.lock_outline_rounded, size: 12, color: AppColors.textMuted),
          SizedBox(width: 3),
          Text(
            '普通成员',
            style: TextStyle(
              fontSize: AppFontSize.caption,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

/// FIG.12 分段条：相册数量来自时间轴 total；三段分别进入相册 / 日记 / 识别样本。
class PetSegments extends StatelessWidget {
  const PetSegments({
    super.key,
    required this.pet,
    this.albumTotal,
    this.onAlbumTap,
    this.onDiaryTap,
    this.onSamplesTap,
  });

  final Pet pet;
  final int? albumTotal;
  final VoidCallback? onAlbumTap;
  final VoidCallback? onDiaryTap;
  final VoidCallback? onSamplesTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xs),
        decoration: BoxDecoration(
          color: AppColors.divider,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(
          children: <Widget>[
            _Segment(
              key: const Key('segment-album'),
              label: '相册',
              value: albumTotal?.toString(),
              selected: true,
              onTap: onAlbumTap,
            ),
            _Segment(
              key: const Key('segment-diary'),
              label: '日记',
              onTap: onDiaryTap,
            ),
            _Segment(
              key: const Key('segment-samples'),
              label: '识别样本',
              value: pet.sampleCount.toString(),
              onTap: onSamplesTap,
            ),
          ],
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    super.key,
    required this.label,
    this.value,
    this.selected = false,
    this.onTap,
  });

  final String label;
  final String? value;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          decoration: BoxDecoration(
            color: selected ? AppColors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(
                label,
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected ? AppColors.text : AppColors.textMuted,
                ),
              ),
              if (value != null) ...<Widget>[
                const SizedBox(width: AppSpacing.xs),
                Text(
                  value!,
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// FIG.12 详情卡：类型 / 出生 / 品种 / 备注。
class PetDetailCard extends StatelessWidget {
  const PetDetailCard({super.key, required this.pet});

  final Pet pet;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final birth = pet.birthDate == null
        ? '未知'
        : '${formatDay(pet.birthDate!)} · ${petAgeLabel(pet.birthDate)}';
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          InfoRow(label: '类型', value: pet.type),
          const SizedBox(height: AppSpacing.md),
          InfoRow(label: '出生', value: birth),
          const SizedBox(height: AppSpacing.md),
          InfoRow(
            label: '品种',
            value: (pet.breed == null || pet.breed!.isEmpty) ? '暂无' : pet.breed!,
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1),
          const SizedBox(height: AppSpacing.md),
          Text(
            '备注',
            style: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            (pet.note == null || pet.note!.isEmpty) ? '暂无' : pet.note!,
            style: textTheme.bodyMedium?.copyWith(height: 1.6),
          ),
        ],
      ),
    );
  }
}

/// FIG.12 「最近的照片」3 列网格，空态/失败态均局部展示。
class RecentPhotosSection extends StatelessWidget {
  const RecentPhotosSection({
    super.key,
    required this.photos,
    required this.onRetry,
    required this.onTap,
  });

  final AsyncValue<PhotoPage> photos;
  final VoidCallback onRetry;
  final void Function(Photo photo) onTap;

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
            '最近的照片',
            style: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
          ),
          const SizedBox(height: AppSpacing.sm),
          photos.when(
            data: (page) => page.list.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.lg,
                    ),
                    child: Text(
                      '还没有照片，去相册记录第一张吧。',
                      style: textTheme.bodySmall
                          ?.copyWith(color: AppColors.textMuted),
                    ),
                  )
                : _PhotoGrid(photos: page.list, onTap: onTap),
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
            error: (error, _) => SizedBox(
              height: 180,
              child: ErrorRetryView(
                message: '照片加载失败',
                onRetry: onRetry,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoGrid extends StatelessWidget {
  const _PhotoGrid({required this.photos, required this.onTap});

  final List<Photo> photos;
  final void Function(Photo photo) onTap;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: AppSpacing.sm,
      crossAxisSpacing: AppSpacing.sm,
      children: <Widget>[
        for (final photo in photos)
          GestureDetector(
            onTap: () => onTap(photo),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: PhotoImage(
                path: photo.thumbUrl ?? photo.url,
                fit: BoxFit.cover,
              ),
            ),
          ),
      ],
    );
  }
}

/// Mock 缩略图返回的是 assets 路径；真实后端会返回 http URL，两者都支持。
class PhotoImage extends StatelessWidget {
  const PhotoImage({super.key, required this.path, this.fit = BoxFit.cover});

  final String? path;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final value = path ?? '';
    if (value.startsWith('assets/')) {
      return Image.asset(
        value,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => const _PhotoFallback(),
      );
    }
    if (value.startsWith('http')) {
      return Image.network(
        value,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => const _PhotoFallback(),
      );
    }
    return const _PhotoFallback();
  }
}

class _PhotoFallback extends StatelessWidget {
  const _PhotoFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primarySoft,
      alignment: Alignment.center,
      child: const Icon(
        Icons.pets_rounded,
        size: 28,
        color: AppColors.primary,
      ),
    );
  }
}
