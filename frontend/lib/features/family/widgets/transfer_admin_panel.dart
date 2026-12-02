import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../app/theme.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../data/models/models.dart';
import '../family_data.dart';
import 'family_widgets.dart';

Future<void> showTransferAdminSheet(
  BuildContext context,
  FamilyOverview overview, {
  int? initialUserId,
}) {
  return showAppSheet<void>(
    context,
    TransferAdminPanel(
      overview: overview,
      initialUserId: initialUserId,
      onClose: () => Navigator.of(context).pop(),
    ),
  );
}

/// FIG.08 转让管理员。
class TransferAdminPanel extends ConsumerStatefulWidget {
  const TransferAdminPanel({
    super.key,
    required this.overview,
    this.initialUserId,
    this.onClose,
    this.onTransferred,
  });

  final FamilyOverview overview;
  final int? initialUserId;
  final VoidCallback? onClose;

  /// 转让成功后关闭外层弹层；为空时退回 [onClose]。
  final VoidCallback? onTransferred;

  @override
  ConsumerState<TransferAdminPanel> createState() => _TransferAdminPanelState();
}

class _TransferAdminPanelState extends ConsumerState<TransferAdminPanel> {
  int? _selectedUserId;
  bool _busy = false;
  String? _error;

  List<Member> get _candidates {
    final myId = widget.overview.me?.userId;
    return widget.overview.current.members
        .where((member) => member.userId != myId && member.role == 'MEMBER')
        .toList();
  }

  @override
  void initState() {
    super.initState();
    final candidates = _candidates;
    if (candidates.isEmpty) return;
    final initial = widget.initialUserId;
    final match = candidates.where((member) => member.userId == initial);
    _selectedUserId =
        match.isEmpty ? candidates.first.userId : match.first.userId;
  }

  Member? get _selected {
    for (final member in _candidates) {
      if (member.userId == _selectedUserId) return member;
    }
    return null;
  }

  Future<void> _transfer() async {
    final target = _selected;
    if (target == null || _busy) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    final result =
        await ref.read(familyRepositoryProvider).transferAdmin(target.userId);
    if (!mounted) return;
    setState(() => _busy = false);
    final error = result.error;
    if (error != null) {
      setState(() => _error = error.userMessage);
      return;
    }
    ref.invalidate(familyOverviewProvider);
    messenger.showSnackBar(
      SnackBar(content: Text('已转让给 ${target.displayName}，你现在是普通成员')),
    );
    (widget.onTransferred ?? widget.onClose)?.call();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final candidates = _candidates;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          '转让管理员',
          style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          '转让后你成为普通成员，只能编辑自己上传的照片与日记；'
          '编辑宠物档案、生成邀请码由新管理员执行。',
          style: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (candidates.isEmpty)
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Text(
              '暂无可转让的普通成员。请先邀请家人加入，再转让管理员。',
              style: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Column(
              children: <Widget>[
                for (var i = 0; i < candidates.length; i++) ...<Widget>[
                  if (i > 0)
                    const Divider(height: 1, indent: 72, endIndent: 16),
                  _CandidateTile(
                    member: candidates[i],
                    selected: candidates[i].userId == _selectedUserId,
                    onTap: () => setState(
                      () => _selectedUserId = candidates[i].userId,
                    ),
                  ),
                ],
              ],
            ),
          ),
        const SizedBox(height: AppSpacing.lg),
        const InfoRow(label: '唯一管理员', value: '不能直接退出，需先转让或解散'),
        const SizedBox(height: AppSpacing.xs),
        const InfoRow(label: '生效范围', value: '双方角色即时刷新，无需重新登录'),
        if (_error != null) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          Text(
            _error!,
            style: textTheme.bodySmall?.copyWith(color: AppColors.danger),
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        Row(
          children: <Widget>[
            Expanded(
              child: OutlinedButton(
                onPressed:
                    widget.onClose ?? () => Navigator.of(context).maybePop(),
                child: Text(widget.onClose == null ? '返回' : '取消'),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: FilledButton(
                onPressed:
                    _busy || candidates.isEmpty || _selected == null
                        ? null
                        : _transfer,
                child: Text(
                  _selected == null ? '转让管理员' : '转让给${_selected!.displayName}',
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CandidateTile extends StatelessWidget {
  const _CandidateTile({
    required this.member,
    required this.selected,
    required this.onTap,
  });

  final Member member;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: <Widget>[
            MemberAvatar(member: member, radius: 20),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    member.displayName,
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '加入于 ${formatMonth(member.joinedAt)}',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
            Icon(
              selected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked,
              color: selected ? AppColors.primary : AppColors.divider,
            ),
          ],
        ),
      ),
    );
  }
}
