import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../app/theme.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../data/models/models.dart';
import '../family_data.dart';
import 'family_dialogs.dart';
import 'family_widgets.dart';
import 'transfer_admin_panel.dart';

Future<void> showMemberActionSheet(
  BuildContext context,
  FamilyOverview overview,
  Member member,
) {
  return showAppSheet<void>(
    context,
    MemberActionPanel(
      overview: overview,
      member: member,
      onClose: () => Navigator.of(context).pop(),
    ),
  );
}

/// FIG.06 成员操作动作表。
class MemberActionPanel extends ConsumerStatefulWidget {
  const MemberActionPanel({
    super.key,
    required this.overview,
    required this.member,
    this.onClose,
  });

  final FamilyOverview overview;
  final Member member;
  final VoidCallback? onClose;

  @override
  ConsumerState<MemberActionPanel> createState() => _MemberActionPanelState();
}

class _MemberActionPanelState extends ConsumerState<MemberActionPanel> {
  bool _busy = false;
  bool _showTransfer = false;

  Member get _member => widget.member;

  Future<void> _remove() async {
    final confirmed = await showRemoveMemberDialog(context, _member);
    if (confirmed != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    final result =
        await ref.read(familyRepositoryProvider).removeMember(_member.userId);
    if (!mounted) return;
    setState(() => _busy = false);
    final error = result.error;
    if (error != null) {
      messenger.showSnackBar(
        SnackBar(content: Text(error.userMessage)),
      );
      return;
    }
    ref.invalidate(familyOverviewProvider);
    messenger.showSnackBar(
      SnackBar(content: Text('已移除 ${_member.displayName}')),
    );
    widget.onClose?.call();
  }

  @override
  Widget build(BuildContext context) {
    if (_showTransfer) {
      return TransferAdminPanel(
        overview: widget.overview,
        initialUserId: _member.userId,
        onClose: () => setState(() => _showTransfer = false),
        onTransferred: widget.onClose,
      );
    }

    final textTheme = Theme.of(context).textTheme;
    final isAdmin = widget.overview.isAdmin;
    final isMe = _member.isMe;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            MemberAvatar(member: _member, radius: 28),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Flexible(
                        child: Text(
                          _member.displayName + (isMe ? '（我）' : ''),
                          style: textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w600),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      RoleChip(role: _member.role),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _member.account,
                    style: textTheme.bodySmall
                        ?.copyWith(color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          isMe
              ? '这是你自己。家庭始终保留至少一名管理员，退出家庭请在家庭设置中操作。'
              : '移除后本人立即失去访问权，内容保留在本家庭。'
                  '${_member.displayName} 加入于 ${formatMonth(_member.joinedAt)}。',
          style: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (isAdmin && !isMe)
          Material(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: <Widget>[
                if (_member.role == 'MEMBER')
                  ListTile(
                    leading: const Icon(
                      Icons.swap_horiz_rounded,
                      color: AppColors.success,
                    ),
                    title: const Text('转让管理员'),
                    subtitle: const Text('转让后你成为普通成员'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: _busy
                        ? null
                        : () => setState(() => _showTransfer = true),
                  ),
                if (_member.role == 'MEMBER')
                  const Divider(height: 1, indent: 56),
                ListTile(
                  leading: const Icon(
                    Icons.person_remove_outlined,
                    color: AppColors.danger,
                  ),
                  title: Text(
                    '移除成员',
                    style: const TextStyle(color: AppColors.danger),
                  ),
                  subtitle: const Text('对方需重新用邀请码加入'),
                  onTap: _busy ? null : _remove,
                ),
              ],
            ),
          )
        else if (isAdmin && isMe)
          const InfoRow(label: '提示', value: '不能移除或转让自己')
        else
          const InfoRow(label: '提示', value: '只有管理员可以管理成员'),
        const SizedBox(height: AppSpacing.xl),
        OutlinedButton(
          onPressed: widget.onClose ?? () => Navigator.of(context).maybePop(),
          child: Text(widget.onClose == null ? '返回' : '取消'),
        ),
      ],
    );
  }
}
