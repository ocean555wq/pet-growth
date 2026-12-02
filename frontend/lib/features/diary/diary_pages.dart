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
import 'diary_data.dart';

int? _petIdOf(BuildContext context) =>
    int.tryParse(GoRouterState.of(context).pathParameters['petId'] ?? '');

int? _diaryIdOf(BuildContext context) =>
    int.tryParse(GoRouterState.of(context).pathParameters['diaryId'] ?? '');

void _toastOn(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}

/// FIG.28 成长日记列表。
class DiaryListPage extends ConsumerStatefulWidget {
  const DiaryListPage({super.key});

  @override
  ConsumerState<DiaryListPage> createState() => _DiaryListPageState();
}

class _DiaryListPageState extends ConsumerState<DiaryListPage> {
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
    if (petId == null || !_scroll.hasClients) return;
    if (_scroll.position.extentAfter > 240) return;
    final current = ref.read(diaryListProvider(petId)).valueOrNull;
    if (current == null || !current.hasMore || current.loadMoreError != null) {
      return;
    }
    ref.read(diaryListProvider(petId).notifier).loadMore();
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
        appBar: AppBar(title: const Text('日记')),
        body: const Center(child: Text('宠物不存在或已删除')),
      );
    }
    _petId = petId;
    final list = ref.watch(diaryListProvider(petId));
    final overview = ref.watch(familyOverviewProvider).valueOrNull;
    final isAdmin = overview?.isAdmin ?? false;
    final myUserId = ref.watch(sessionControllerProvider).state.userId;
    String? petName;
    for (final pet in overview?.pets ?? const <Pet>[]) {
      if (pet.id == petId) petName = pet.name;
    }

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: <Widget>[
            const Text('日记'),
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
            key: const Key('diary-quick'),
            tooltip: '快速写日记',
            icon: const Icon(Icons.add_comment_outlined),
            onPressed: () {
              ref.read(currentPetIdProvider.notifier).state = petId;
              context.push('/diaries/quick');
            },
          ),
          IconButton(
            key: const Key('diary-write'),
            tooltip: '写日记',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              ref.read(currentPetIdProvider.notifier).state = petId;
              context.push('/diaries/new');
            },
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: list.when(
        data: (state) => _buildBody(
          petId: petId,
          state: state,
          isAdmin: isAdmin,
          myUserId: myUserId,
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _errorBody(error, petId),
      ),
      bottomNavigationBar: AppBottomNav(current: AppTab.diary, petId: petId),
    );
  }

  Widget _errorBody(Object error, int petId) {
    final apiError = error is ApiException ? error : null;
    if (apiError?.code == ErrorCode.petNotFound) {
      return const Center(child: Text('宠物不存在或已删除'));
    }
    return ErrorRetryView(
      message: apiError?.userMessage ?? '加载日记失败，请稍后重试',
      onRetry: () => ref.invalidate(diaryListProvider(petId)),
    );
  }

  Widget _buildBody({
    required int petId,
    required DiaryListState state,
    required bool isAdmin,
    required int? myUserId,
  }) {
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(diaryListProvider(petId));
        await ref.read(diaryListProvider(petId).future);
      },
      child: ListView(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: AppSpacing.xl),
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            child: Text(
              state.diaries.isEmpty
                  ? '还没有日记'
                  : '按创建时间倒序 · 共 ${state.total} 篇',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: AppColors.textMuted),
            ),
          ),
          if (state.diaries.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.xxl,
              ),
              child: Column(
                children: <Widget>[
                  const Icon(
                    Icons.edit_note_outlined,
                    size: 44,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    '还没有日记，点击右上角写下第一篇',
                    key: const Key('diary-empty'),
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: AppColors.textMuted),
                  ),
                ],
              ),
            )
          else
            for (final diary in state.diaries)
              _DiaryCard(
                diary: diary,
                canEdit: canEditDiary(
                  isAdmin: isAdmin,
                  createdBy: diary.createdBy,
                  myUserId: myUserId,
                ),
                onTap: () => context.push('/diaries/${diary.id}'),
              ),
          if (state.diaries.isNotEmpty) _buildFooter(petId, state),
        ],
      ),
    );
  }

  Widget _buildFooter(int petId, DiaryListState state) {
    if (!state.hasMore) {
      return Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Center(
          child: Text(
            '已全部加载 · 共 ${state.total} 篇',
            key: const Key('diary-all-loaded'),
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
                key: const Key('diary-load-more'),
                onPressed: () =>
                    ref.read(diaryListProvider(petId).notifier).loadMore(),
                child: Text(state.loadMoreError ?? '加载更多'),
              ),
      ),
    );
  }
}

class _DiaryCard extends StatelessWidget {
  const _DiaryCard({
    required this.diary,
    required this.canEdit,
    required this.onTap,
  });

  final Diary diary;
  final bool canEdit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: Key('diary-card-${diary.id}'),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  diaryListDateLabel(diary.createdAt),
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: AppFontSize.caption,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  diaryPreview(diary.content),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyLarge?.copyWith(height: 1.5),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        diary.createdByActive
                            ? diary.createdByName
                            : '${diary.createdByName}（已移出成员）',
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall
                            ?.copyWith(color: AppColors.textMuted),
                      ),
                    ),
                    if (canEdit)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: const Text(
                          '可编辑',
                          style: TextStyle(
                            fontSize: AppFontSize.caption,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// FIG.29 新增 / 编辑日记（编辑复用 `?id=` 查询参数）。
class DiaryCreatePage extends ConsumerWidget {
  const DiaryCreatePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final queryId = int.tryParse(
      GoRouterState.of(context).uri.queryParameters['id'] ?? '',
    );
    if (queryId == null) {
      return const _DiaryForm(editingId: null, initialContent: '');
    }
    final detail = ref.watch(diaryDetailProvider(queryId));
    return detail.when(
      data: (diary) => _DiaryForm(
        editingId: diary.id,
        initialContent: diary.content,
        diaryPetId: diary.petId,
      ),
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('编辑日记')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) {
        final apiError = error is ApiException ? error : null;
        if (apiError?.code == ErrorCode.diaryNotFound) {
          return Scaffold(
            appBar: AppBar(title: const Text('编辑日记')),
            body: const Center(child: Text('日记不存在或已删除')),
          );
        }
        return Scaffold(
          appBar: AppBar(title: const Text('编辑日记')),
          body: ErrorRetryView(
            message: apiError?.userMessage ?? '加载日记失败，请稍后重试',
            onRetry: () => ref.invalidate(diaryDetailProvider(queryId)),
          ),
        );
      },
    );
  }
}

class _DiaryForm extends ConsumerStatefulWidget {
  const _DiaryForm({
    required this.editingId,
    required this.initialContent,
    this.diaryPetId,
  });

  final int? editingId;
  final String initialContent;
  final int? diaryPetId;

  @override
  ConsumerState<_DiaryForm> createState() => _DiaryFormState();
}

class _DiaryFormState extends ConsumerState<_DiaryForm> {
  late final TextEditingController _content =
      TextEditingController(text: widget.initialContent);
  bool _saving = false;

  bool get _editing => widget.editingId != null;

  @override
  void dispose() {
    _content.dispose();
    super.dispose();
  }

  int? _resolvePetId(List<Pet> pets, int? selected) {
    if (_editing) return widget.diaryPetId;
    if (selected != null) {
      for (final pet in pets) {
        if (pet.id == selected) return selected;
      }
    }
    return pets.isEmpty ? null : pets.first.id;
  }

  void _cancel() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/pets');
    }
  }

  Future<void> _save(int? petId) async {
    final text = _content.text.trim();
    if (text.isEmpty) {
      _toastOn(context, '请填写内容');
      return;
    }
    final editingId = widget.editingId;
    if (editingId == null && petId == null) {
      _toastOn(context, '暂无可选的宠物');
      return;
    }
    setState(() => _saving = true);
    final repo = ref.read(diaryRepositoryProvider);
    try {
      final result = editingId != null
          ? await repo.update(editingId, text)
          : await repo.create(petId!, text);
      if (!mounted) return;
      final error = result.error;
      if (error != null) {
        _toastOn(context, error.userMessage);
        return;
      }
      final saved = result.requireData();
      ref.invalidate(diaryListProvider(saved.petId));
      if (editingId != null) ref.invalidate(diaryDetailProvider(editingId));
      _toastOn(context, editingId != null ? '日记已更新' : '已保存日记');
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/pets/${saved.petId}/diaries');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final overview = ref.watch(familyOverviewProvider).valueOrNull;
    final pets = overview?.pets ?? const <Pet>[];
    final selected = ref.watch(currentPetIdProvider);
    final petId = _resolvePetId(pets, selected);
    String? petName;
    for (final pet in pets) {
      if (pet.id == petId) petName = pet.name;
    }

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 72,
        leading: TextButton(
          key: const Key('diary-cancel'),
          onPressed: _cancel,
          child: const Text('取消'),
        ),
        title: Text(_editing ? '编辑日记' : '写日记'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                '当前宠物',
                style: textTheme.bodySmall
                    ?.copyWith(color: AppColors.textMuted),
              ),
              const SizedBox(width: AppSpacing.sm),
              Container(
                key: const Key('diary-pet'),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Text(
                  petName ?? '暂无可选宠物',
                  style: const TextStyle(
                    fontSize: AppFontSize.caption,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            key: const Key('diary-content'),
            controller: _content,
            minLines: 8,
            maxLines: null,
            maxLength: 2000,
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.newline,
            decoration: const InputDecoration(
              hintText: '写下今天的点滴…',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Text(
              '创建时间与创建者由系统自动记录，不手动填写。保存后列表按时间倒序刷新。纯文字，照片请在成长相册管理。',
              style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(
            key: const Key('diary-save'),
            onPressed: _saving ? null : () => _save(petId),
            child: Text(_editing ? '保存修改' : '保存日记'),
          ),
        ],
      ),
    );
  }
}

/// FIG.30 日记详情。
class DiaryDetailPage extends ConsumerStatefulWidget {
  const DiaryDetailPage({super.key});

  @override
  ConsumerState<DiaryDetailPage> createState() => _DiaryDetailPageState();
}

class _DiaryDetailPageState extends ConsumerState<DiaryDetailPage> {
  bool _missingNotified = false;

  @override
  Widget build(BuildContext context) {
    final diaryId = _diaryIdOf(context);
    if (diaryId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('日记')),
        body: const Center(child: Text('日记不存在或已删除')),
      );
    }
    final detail = ref.watch(diaryDetailProvider(diaryId));
    final overview = ref.watch(familyOverviewProvider).valueOrNull;
    final isAdmin = overview?.isAdmin ?? false;
    final myUserId = ref.watch(sessionControllerProvider).state.userId;

    ref.listen<AsyncValue<Diary>>(diaryDetailProvider(diaryId), (previous, next) {
      final error = next.error;
      if (error is ApiException &&
          error.code == ErrorCode.diaryNotFound &&
          !_missingNotified) {
        _missingNotified = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          _toastOn(context, '日记不存在或已删除');
          if (context.canPop()) context.pop();
        });
      }
    });

    final current = detail.valueOrNull;
    final canEdit = current != null &&
        canEditDiary(
          isAdmin: isAdmin,
          createdBy: current.createdBy,
          myUserId: myUserId,
        );

    return Scaffold(
      appBar: AppBar(
        title: const Text('日记'),
        actions: <Widget>[
          if (canEdit)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.xs),
              child: TextButton(
                key: const Key('diary-edit-top'),
                onPressed: () => context.push('/diaries/new?id=$diaryId'),
                child: const Text('编辑'),
              ),
            ),
        ],
      ),
      body: detail.when(
        data: (diary) => _buildDetail(
          diary: diary,
          isAdmin: isAdmin,
          myUserId: myUserId,
          overview: overview,
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) {
          final apiError = error is ApiException ? error : null;
          if (apiError?.code == ErrorCode.diaryNotFound) {
            return const Center(child: Text('日记不存在或已删除'));
          }
          return ErrorRetryView(
            message: apiError?.userMessage ?? '加载日记失败，请稍后重试',
            onRetry: () => ref.invalidate(diaryDetailProvider(diaryId)),
          );
        },
      ),
    );
  }

  Widget _buildDetail({
    required Diary diary,
    required bool isAdmin,
    required int? myUserId,
    required FamilyOverview? overview,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final canEdit = canEditDiary(
      isAdmin: isAdmin,
      createdBy: diary.createdBy,
      myUserId: myUserId,
    );
    final isMine = myUserId != null && diary.createdBy == myUserId;
    final member = overview == null
        ? null
        : findMember(overview.current, diary.createdBy);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            diaryDetailDateLabel(diary.createdAt),
            style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            diary.content,
            style: textTheme.bodyLarge?.copyWith(height: 1.6),
          ),
          if (diary.updatedAt.isAfter(diary.createdAt)) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            Text(
              '最后更新 ${formatMinute(diary.updatedAt)}',
              style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          const Divider(),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: <Widget>[
              CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.primarySoft,
                child: Text(
                  memberInitial(diary.createdByName),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            diary.createdByActive
                                ? diary.createdByName
                                : '${diary.createdByName}（已移出成员）',
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                        if (member != null) ...<Widget>[
                          const SizedBox(width: AppSpacing.sm),
                          RoleChip(role: member.role),
                        ],
                        if (isMine) ...<Widget>[
                          const SizedBox(width: AppSpacing.sm),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.success.withValues(alpha: 0.14),
                              borderRadius:
                                  BorderRadius.circular(AppRadius.sm),
                            ),
                            child: const Text(
                              '本人记录',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: AppColors.success,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '创建于 ${formatMinute(diary.createdAt)}',
                      style: textTheme.bodySmall
                          ?.copyWith(color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          if (canEdit)
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton(
                    key: const Key('diary-edit'),
                    onPressed: () =>
                        context.push('/diaries/new?id=${diary.id}'),
                    child: const Text('编辑'),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: FilledButton(
                    key: const Key('diary-delete'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.danger,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () =>
                        context.push('/diaries/${diary.id}/delete'),
                    child: const Text('删除'),
                  ),
                ),
              ],
            )
          else
            Text(
              '仅创建者或管理员可编辑、删除这篇日记。',
              style:
                  textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
            ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: const Key('diary-goto-album'),
              onPressed: () => context.push('/pets/${diary.petId}/photos'),
              icon: const Icon(Icons.photo_library_outlined, size: 18),
              label: const Text('去看相册'),
            ),
          ),
        ],
      ),
    );
  }
}

/// FIG.31 快速写日记（以底部弹层形态覆盖当前页）。
class DiaryQuickPage extends ConsumerStatefulWidget {
  const DiaryQuickPage({super.key});

  @override
  ConsumerState<DiaryQuickPage> createState() => _DiaryQuickPageState();
}

class _DiaryQuickPageState extends ConsumerState<DiaryQuickPage> {
  final TextEditingController _content = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _content.dispose();
    super.dispose();
  }

  Future<void> _save(int? petId) async {
    final text = _content.text.trim();
    if (text.isEmpty) {
      _toastOn(context, '请填写内容');
      return;
    }
    if (petId == null) {
      _toastOn(context, '暂无可选的宠物');
      return;
    }
    setState(() => _saving = true);
    try {
      final result =
          await ref.read(diaryRepositoryProvider).create(petId, text);
      if (!mounted) return;
      final error = result.error;
      if (error != null) {
        _toastOn(context, error.userMessage);
        return;
      }
      final saved = result.requireData();
      ref.invalidate(diaryListProvider(saved.petId));
      _toastOn(context, '已保存日记');
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/pets/${saved.petId}/diaries');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final overview = ref.watch(familyOverviewProvider).valueOrNull;
    final pets = overview?.pets ?? const <Pet>[];
    final selected = ref.watch(currentPetIdProvider);
    int? petId;
    if (selected != null) {
      for (final pet in pets) {
        if (pet.id == selected) {
          petId = selected;
          break;
        }
      }
    }
    petId ??= pets.isEmpty ? null : pets.first.id;
    String? petName;
    for (final pet in pets) {
      if (pet.id == petId) petName = pet.name;
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: <Widget>[
          Positioned.fill(
            child: GestureDetector(
              onTap: () {
                if (context.canPop()) context.pop();
              },
              child: Container(
                color: AppColors.text.withValues(alpha: 0.4),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: AppColors.background,
                borderRadius:
                    BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    0,
                    AppSpacing.xl,
                    AppSpacing.xl,
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        const SheetHandle(),
                        Text(
                          '今天记点什么？',
                          style: textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          petName == null
                              ? '保存后自动记下时间与作者。'
                              : '给$petName · 保存后自动记下时间与作者，普通成员只能改自己的日记。',
                          style: textTheme.bodySmall
                              ?.copyWith(color: AppColors.textMuted),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        TextField(
                          key: const Key('quick-content'),
                          controller: _content,
                          minLines: 4,
                          maxLines: null,
                          maxLength: 2000,
                          keyboardType: TextInputType.multiline,
                          textInputAction: TextInputAction.newline,
                          decoration: const InputDecoration(
                            hintText: '写下今天的点滴…',
                            alignLabelWithHint: true,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          '不提供照片附件与事件分类；照片统一在成长相册管理。',
                          style: textTheme.bodySmall
                              ?.copyWith(color: AppColors.textMuted),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: OutlinedButton(
                                key: const Key('quick-cancel'),
                                onPressed: () {
                                  if (context.canPop()) context.pop();
                                },
                                child: const Text('取消'),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: FilledButton(
                                key: const Key('quick-save'),
                                onPressed:
                                    _saving ? null : () => _save(petId),
                                child: const Text('保存'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// FIG.32 删除日记确认。
class DiaryDeletePage extends ConsumerStatefulWidget {
  const DiaryDeletePage({super.key});

  @override
  ConsumerState<DiaryDeletePage> createState() => _DiaryDeletePageState();
}

class _DiaryDeletePageState extends ConsumerState<DiaryDeletePage> {
  bool _missingNotified = false;
  bool _deleting = false;

  Future<void> _confirmDelete(Diary diary) async {
    setState(() => _deleting = true);
    try {
      final result =
          await ref.read(diaryRepositoryProvider).delete(diary.id);
      if (!mounted) return;
      final error = result.error;
      if (error != null) {
        _toastOn(context, error.userMessage);
        return;
      }
      ref.invalidate(diaryListProvider(diary.petId));
      _toastOn(context, '日记已删除');
      context.go('/pets/${diary.petId}/diaries');
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final diaryId = _diaryIdOf(context);
    if (diaryId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('删除日记')),
        body: const Center(child: Text('日记不存在或已删除')),
      );
    }
    final detail = ref.watch(diaryDetailProvider(diaryId));
    final overview = ref.watch(familyOverviewProvider).valueOrNull;
    final isAdmin = overview?.isAdmin ?? false;
    final myUserId = ref.watch(sessionControllerProvider).state.userId;

    ref.listen<AsyncValue<Diary>>(diaryDetailProvider(diaryId), (previous, next) {
      final error = next.error;
      if (error is ApiException &&
          error.code == ErrorCode.diaryNotFound &&
          !_missingNotified) {
        _missingNotified = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          _toastOn(context, '日记不存在或已删除');
          if (context.canPop()) context.pop();
        });
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('删除日记')),
      body: detail.when(
        data: (diary) {
          final canEdit = canEditDiary(
            isAdmin: isAdmin,
            createdBy: diary.createdBy,
            myUserId: myUserId,
          );
          return _buildCard(diary, canEdit);
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) {
          final apiError = error is ApiException ? error : null;
          if (apiError?.code == ErrorCode.diaryNotFound) {
            return const Center(child: Text('日记不存在或已删除'));
          }
          return ErrorRetryView(
            message: apiError?.userMessage ?? '加载日记失败，请稍后重试',
            onRetry: () => ref.invalidate(diaryDetailProvider(diaryId)),
          );
        },
      ),
    );
  }

  Widget _buildCard(Diary diary, bool canEdit) {
    final textTheme = Theme.of(context).textTheme;
    return Stack(
      children: <Widget>[
        Positioned.fill(
          child: Container(color: AppColors.text.withValues(alpha: 0.3)),
        ),
        Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Material(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '删除这篇日记？',
                      style: textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      '删除后无法恢复。相册里同一天的照片不受影响。',
                      style: textTheme.bodyMedium
                          ?.copyWith(color: AppColors.textMuted),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      diaryPreview(diary.content),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    const Divider(),
                    const SizedBox(height: AppSpacing.md),
                    if (!canEdit) ...<Widget>[
                      Text(
                        '你没有操作权限',
                        key: const Key('diary-delete-forbidden'),
                        style: textTheme.bodyMedium
                            ?.copyWith(color: AppColors.danger),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      OutlinedButton(
                        onPressed: () {
                          if (context.canPop()) context.pop();
                        },
                        child: const Text('返回'),
                      ),
                    ] else
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: OutlinedButton(
                              key: const Key('diary-keep'),
                              onPressed: () {
                                if (context.canPop()) context.pop();
                              },
                              child: const Text('保留'),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: FilledButton(
                              key: const Key('diary-confirm-delete'),
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.danger,
                                foregroundColor: Colors.white,
                                minimumSize: const Size.fromHeight(48),
                              ),
                              onPressed: _deleting
                                  ? null
                                  : () => _confirmDelete(diary),
                              child: const Text('删除'),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
