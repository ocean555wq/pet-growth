import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/api_exception.dart';
import '../../data/models/models.dart';

/// 日记翻页大小。
const int diaryPageSize = 30;

/// FIG.28 日记列表分页状态：已加载日记 + 服务端总数。
class DiaryListState {
  const DiaryListState({
    required this.diaries,
    required this.total,
    required this.page,
    this.loadingMore = false,
    this.loadMoreError,
  });

  final List<Diary> diaries;
  final int total;
  final int page;
  final bool loadingMore;
  final String? loadMoreError;

  bool get hasMore => diaries.length < total;
}

class DiaryListController
    extends AutoDisposeFamilyAsyncNotifier<DiaryListState, int> {
  @override
  Future<DiaryListState> build(int petId) async {
    final page = await _fetch(petId, 1);
    return DiaryListState(
      diaries: page.list,
      total: page.total,
      page: page.page,
    );
  }

  Future<DiaryPage> _fetch(int petId, int page) async {
    final result = await ref
        .read(diaryRepositoryProvider)
        .list(petId, page: page, size: diaryPageSize);
    final error = result.error;
    if (error != null) throw error;
    return result.requireData();
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || current.loadingMore || !current.hasMore) return;
    state = AsyncData(DiaryListState(
      diaries: current.diaries,
      total: current.total,
      page: current.page,
      loadingMore: true,
    ));
    try {
      final page = await _fetch(arg, current.page + 1);
      final seen = current.diaries.map((diary) => diary.id).toSet();
      final merged = <Diary>[
        ...current.diaries,
        ...page.list.where((diary) => !seen.contains(diary.id)),
      ];
      state = AsyncData(DiaryListState(
        diaries: merged,
        total: page.total,
        page: page.page,
      ));
    } catch (error) {
      final message = error is ApiException
          ? error.userMessage
          : '加载更多失败，请稍后重试';
      state = AsyncData(DiaryListState(
        diaries: current.diaries,
        total: current.total,
        page: current.page,
        loadMoreError: message,
      ));
    }
  }
}

final diaryListProvider = AsyncNotifierProvider.autoDispose
    .family<DiaryListController, DiaryListState, int>(DiaryListController.new);

/// 单篇日记详情。
final diaryDetailProvider =
    FutureProvider.autoDispose.family<Diary, int>((ref, diaryId) async {
  final result = await ref.watch(diaryRepositoryProvider).detail(diaryId);
  final error = result.error;
  if (error != null) throw error;
  return result.requireData();
});

const List<String> _weekdayCn = <String>[
  '周一',
  '周二',
  '周三',
  '周四',
  '周五',
  '周六',
  '周日',
];

String weekdayCn(DateTime value) => _weekdayCn[value.weekday - 1];

String _two(int value) => value.toString().padLeft(2, '0');

/// 列表卡片日期：`2026.11.28 · 周六 21:47`。
String diaryListDateLabel(DateTime value) =>
    '${value.year}.${_two(value.month)}.${_two(value.day)} · '
    '${weekdayCn(value)} ${_two(value.hour)}:${_two(value.minute)}';

/// 详情日期：`2026年11月28日 周六 21:47`。
String diaryDetailDateLabel(DateTime value) =>
    '${value.year}年${_two(value.month)}月${_two(value.day)}日 '
    '${weekdayCn(value)} ${_two(value.hour)}:${_two(value.minute)}';

/// 列表预览：折叠换行与多余空白为单空格。
String diaryPreview(String content) =>
    content.replaceAll(RegExp(r'\s+'), ' ').trim();

/// 创建者本人或管理员可编辑/删除（前端仅控制入口可见性）。
bool canEditDiary({
  required bool isAdmin,
  required int createdBy,
  required int? myUserId,
}) =>
    isAdmin || (myUserId != null && createdBy == myUserId);
