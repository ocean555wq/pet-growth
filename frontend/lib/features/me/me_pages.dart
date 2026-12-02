import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/api_exception.dart';
import '../../core/widgets/app_bottom_nav.dart';
import '../../core/widgets/error_retry_view.dart';
import '../album/album_data.dart';
import '../family/family_data.dart';
import '../family/widgets/family_settings_sheet.dart';
import '../family/widgets/family_widgets.dart';
import '../recognize/pet_recognition.dart';

/// FIG.11 我的 · 本机缓存。
class MePage extends ConsumerStatefulWidget {
  const MePage({super.key});

  @override
  ConsumerState<MePage> createState() => _MePageState();
}

class _MePageState extends ConsumerState<MePage> {
  late Future<int> _cacheSize;
  bool _clearing = false;

  @override
  void initState() {
    super.initState();
    _cacheSize = _readCacheSize();
  }

  Future<int> _readCacheSize() async {
    var total = 0;
    try {
      total += await ref.read(appDatabaseProvider).getCacheSize();
    } catch (_) {
      // 本地库未就绪时按 0 计。
    }
    try {
      total += await ref.read(uploadFileStoreProvider).sizeInBytes();
    } catch (_) {
      // 暂存目录不可读时按 0 计。
    }
    return total;
  }

  Future<void> _clearCache() async {
    if (_clearing) return;
    if (ref.read(pendingUploadProvider) != null) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('清除本机缓存？'),
          content: const Text('还有未完成的上传，清除缓存会一并放弃这次上传。'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: TextButton.styleFrom(foregroundColor: AppColors.danger),
              child: const Text('清除缓存'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }
    setState(() => _clearing = true);
    try {
      await ref.read(appDatabaseProvider).clearCache();
    } catch (_) {
      // 本地库未就绪时按已清理处理，不阻塞页面。
    }
    try {
      await ref.read(uploadFileStoreProvider).clearAll();
    } catch (_) {
      // 暂存目录不可写时按已清理处理。
    }
    ref.read(pendingUploadProvider.notifier).clear();
    if (!mounted) return;
    setState(() {
      _clearing = false;
      _cacheSize = _readCacheSize();
    });
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('本机缓存已清除')));
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('退出登录？'),
        content: const Text('退出后需要重新登录，本机缓存会一并清除。'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('退出登录'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      final token = await ref.read(secureStoreProvider).readRefreshToken();
      if (token != null && token.isNotEmpty) {
        await ref.read(authRepositoryProvider).logout(token);
      }
    } catch (_) {
      // 网络失败不阻塞本地退出。
    }
    try {
      await ref.read(appDatabaseProvider).clearCache();
    } catch (_) {
      // 本地库未就绪时忽略。
    }
    try {
      await ref.read(uploadFileStoreProvider).clearAll();
    } catch (_) {
      // 暂存目录不可写时忽略。
    }
    ref.read(pendingUploadProvider.notifier).clear();
    ref.read(lastInviteCodeProvider.notifier).state = null;
    ref.read(currentPetIdProvider.notifier).state = null;
    await ref.read(sessionControllerProvider).logout();
  }

  @override
  Widget build(BuildContext context) {
    final overview = ref.watch(familyOverviewProvider);
    final data = overview.valueOrNull;
    final tabPetId = _tabPetId(ref, data);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: overview.when(
          data: (value) => RefreshIndicator(
            onRefresh: () => ref.refresh(familyOverviewProvider.future),
            child: _buildBody(context, value),
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => ErrorRetryView(
            message: error is ApiException
                ? error.userMessage
                : '加载家庭信息失败，请稍后重试',
            onRetry: () => ref.invalidate(familyOverviewProvider),
          ),
        ),
      ),
      bottomNavigationBar: AppBottomNav(current: AppTab.me, petId: tabPetId),
    );
  }

  int? _tabPetId(WidgetRef ref, FamilyOverview? data) {
    if (data == null || data.pets.isEmpty) return null;
    final current = ref.watch(currentPetIdProvider);
    final match = data.pets.where((pet) => pet.id == current);
    return match.isEmpty ? data.pets.first.id : match.first.id;
  }

  Widget _buildBody(BuildContext context, FamilyOverview overview) {
    final textTheme = Theme.of(context).textTheme;
    final me = overview.me;
    final family = overview.current.family;
    final candidates = overview.pets
        .where((pet) => pet.recognizable)
        .map((pet) => pet.name)
        .toList();

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.xl),
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.sm,
            AppSpacing.md,
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  '我的',
                  style: textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                tooltip: '设置',
                onPressed: () => showFamilySettingsSheet(context, overview),
                icon: const Icon(Icons.settings_outlined),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          child: Row(
            children: <Widget>[
              if (me != null) MemberAvatar(member: me, radius: 32),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      me?.displayName ?? '我',
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      me?.account ?? '',
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.textMuted,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              RoleChip(role: overview.current.myRole),
            ],
          ),
        ),
        SectionCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: <Widget>[
              _InfoTile(label: '家庭', value: family.name),
              const Divider(height: 1, indent: AppSpacing.lg),
              _InfoTile(
                label: '成员',
                value: '${overview.current.members.length} 位',
              ),
              const Divider(height: 1, indent: AppSpacing.lg),
              _InfoTile(
                label: '识别候选',
                value: candidates.isEmpty ? '暂无' : candidates.join(' · '),
              ),
            ],
          ),
        ),
        _SectionLabel('本机数据'),
        SectionCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: <Widget>[
              FutureBuilder<int>(
                future: ref
                    .watch(petRecognitionProvider)
                    .cachedPetCount(overview.pets),
                builder: (context, snapshot) => _InfoTile(
                  label: '识别特征已缓存',
                  value: snapshot.hasData ? '${snapshot.data} / 2 只' : '—',
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Text(
            '两只宠物都生成参考特征后，可以在本机识别照片归属。'
            '换设备、退出登录或清除缓存后，需要重新生成。',
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.textMuted,
              height: 1.5,
            ),
          ),
        ),
        _SectionLabel('账号'),
        SectionCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: <Widget>[
              ListTile(
                title: const Text('清除本机缓存'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    FutureBuilder<int>(
                      future: _cacheSize,
                      builder: (context, snapshot) {
                        final text = _clearing
                            ? '清理中…'
                            : _formatBytes(snapshot.data ?? 0);
                        return Text(
                          text,
                          style: textTheme.bodyMedium?.copyWith(
                            color: AppColors.textMuted,
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    const Icon(
                      Icons.chevron_right,
                      size: 18,
                      color: AppColors.textMuted,
                    ),
                  ],
                ),
                onTap: _clearing ? null : _clearCache,
              ),
              const Divider(height: 1),
              ListTile(
                title: const Center(
                  child: Text(
                    '退出登录',
                    style: TextStyle(color: AppColors.danger),
                  ),
                ),
                onTap: _logout,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.divider.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Text(
              '退出登录或切换身份时清除本机缓存，回到登录页。',
              style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'PET-APP 1.0.0 · 资料仅家庭可见',
          textAlign: TextAlign.center,
          style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
        ),
      ],
    );
  }

  String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 B';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / 1024 / 1024).toStringAsFixed(1)} MB';
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.xs,
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: AppColors.textMuted),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(label),
      trailing: Text(
        value,
        style: Theme.of(context).textTheme.bodyMedium
            ?.copyWith(color: AppColors.textMuted),
      ),
    );
  }
}
