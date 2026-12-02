import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/error_code.dart';
import '../../core/widgets/session_notice_banner.dart';
import '../../data/models/models.dart';
import 'family_actions.dart';
import 'family_data.dart';
import 'family_gate.dart';
import 'widgets/dissolve_family_panel.dart';
import 'widgets/family_widgets.dart';
import 'widgets/invite_code_panel.dart';
import 'widgets/member_action_panel.dart';
import 'widgets/transfer_admin_panel.dart';

/// FIG.03 创建 / 加入家庭。
class FamilySetupPage extends ConsumerStatefulWidget {
  const FamilySetupPage({super.key});

  @override
  ConsumerState<FamilySetupPage> createState() => _FamilySetupPageState();
}

class _FamilySetupPageState extends ConsumerState<FamilySetupPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _inviteController = TextEditingController();
  int _tab = 0;
  bool _busy = false;
  String? _error;
  String? _sessionNotice;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final notice = ref.read(sessionNoticeProvider);
      if (notice != null) {
        ref.read(sessionNoticeProvider.notifier).state = null;
        setState(() => _sessionNotice = notice);
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _inviteController.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (_busy) return;
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = '请输入家庭名称');
      return;
    }
    if (name.length > 64) {
      setState(() => _error = '家庭名称最多 64 个字');
      return;
    }
    FocusScope.of(context).unfocus();
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });

    final result = await ref.read(familyRepositoryProvider).create(name);
    if (!mounted) return;
    final error = result.error;
    if (error != null) {
      if (error.code == ErrorCode.familyExists) {
        await _recoverExisting(messenger);
        return;
      }
      setState(() {
        _busy = false;
        _error = error.userMessage;
      });
      return;
    }
    await _enter(result.requireData().id, messenger, '家庭已创建');
  }

  Future<void> _join() async {
    if (_busy) return;
    final inviteCode = _inviteController.text.trim();
    if (inviteCode.isEmpty) {
      setState(() => _error = '请输入邀请码');
      return;
    }
    FocusScope.of(context).unfocus();
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });

    final result = await ref.read(familyRepositoryProvider).join(inviteCode);
    if (!mounted) return;
    final error = result.error;
    if (error != null) {
      if (error.code == ErrorCode.familyExists) {
        await _recoverExisting(messenger);
        return;
      }
      setState(() {
        _busy = false;
        _error = error.userMessage;
      });
      return;
    }
    await _enter(
      result.requireData().family.id,
      messenger,
      '已加入家庭',
    );
  }

  /// 20001 说明服务端已有家庭（如换设备登录），回填后直接离开 setup。
  Future<void> _recoverExisting(ScaffoldMessengerState messenger) async {
    final result = await ref.read(familyRepositoryProvider).current();
    if (!mounted) return;
    final error = result.error;
    final current = result.data;
    if (error != null || current == null) {
      setState(() {
        _busy = false;
        _error = error?.userMessage ??
            ErrorCode.messageFor(ErrorCode.familyExists);
      });
      return;
    }
    await _enter(current.family.id, messenger, '已进入家庭');
  }

  Future<void> _enter(
    int familyId,
    ScaffoldMessengerState messenger,
    String text,
  ) async {
    ref.invalidate(familyOverviewProvider);
    await ref.read(sessionControllerProvider).updateFamily(familyId);
    if (!mounted) return;
    setState(() => _busy = false);
    messenger.showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.lg,
        title: Row(
          children: <Widget>[
            const Text('家庭'),
            const SizedBox(width: AppSpacing.sm),
            Text(
              '尚未归属',
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.textMuted,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.xl,
          ),
          children: <Widget>[
            if (_sessionNotice != null) ...<Widget>[
              SessionNoticeBanner(
                key: const Key('setup-session-notice'),
                message: _sessionNotice!,
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Text(
                '一个账号只能加入一个家庭。创建者自动成为管理员；普通成员不能生成邀请码。',
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.text,
                  height: 1.6,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.xs),
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Row(
                children: <Widget>[
                  _SetupTab(
                    key: const Key('setup-tab-create'),
                    label: '创建家庭',
                    selected: _tab == 0,
                    onTap: () => setState(() {
                      _tab = 0;
                      _error = null;
                    }),
                  ),
                  _SetupTab(
                    key: const Key('setup-tab-join'),
                    label: '邀请码加入',
                    selected: _tab == 1,
                    onTap: () => setState(() {
                      _tab = 1;
                      _error = null;
                    }),
                  ),
                ],
              ),
            ),
            if (_error != null) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              Text(
                _error!,
                key: const Key('setup-error'),
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.danger,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            if (_tab == 0) _buildCreate(textTheme) else _buildJoin(textTheme),
          ],
        ),
      ),
    );
  }

  Widget _buildCreate(TextTheme textTheme) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                '家庭名称',
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                '必填',
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.danger,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            key: const Key('setup-family-name'),
            controller: _nameController,
            maxLength: 64,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _create(),
            decoration: const InputDecoration(
              hintText: '例如：梧桐里 3 号',
              counterText: '',
              fillColor: AppColors.background,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '家庭名称只在家庭中显示，不对外公开；资料不共享给其他家庭。',
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.textMuted,
              height: 1.6,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(
            key: const Key('setup-create-submit'),
            onPressed: _busy ? null : _create,
            child: _busy
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.onPrimary,
                    ),
                  )
                : const Text('创建并进入'),
          ),
        ],
      ),
    );
  }

  Widget _buildJoin(TextTheme textTheme) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            '邀请码',
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            key: const Key('setup-invite-code'),
            controller: _inviteController,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _join(),
            decoration: const InputDecoration(
              hintText: '管理员提供的邀请码',
              fillColor: AppColors.background,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '邀请码由管理员生成；过期或次数用尽需重新获取。',
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.textMuted,
              height: 1.6,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton(
            key: const Key('setup-join-submit'),
            onPressed: _busy ? null : _join,
            child: _busy
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('加入家庭'),
          ),
        ],
      ),
    );
  }
}

class _SetupTab extends StatelessWidget {
  const _SetupTab({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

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
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected ? AppColors.text : AppColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}

/// FIG.05 生成邀请码（路由直入版本；FIG.04 用同一面板弹出底部弹层）。
class InviteCodePage extends StatelessWidget {
  const InviteCodePage({super.key});

  @override
  Widget build(BuildContext context) {
    return FamilyGate(
      title: '生成邀请码',
      builder: (context, overview) => ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
        children: <Widget>[InviteCodePanel(overview: overview)],
      ),
    );
  }
}

/// FIG.06 成员操作。可带 `?userId=` 指定成员；不带时列出成员供选择。
class MemberActionPage extends StatelessWidget {
  const MemberActionPage({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = int.tryParse(
      GoRouterState.of(context).uri.queryParameters['userId'] ?? '',
    );
    return FamilyGate(
      title: '成员操作',
      builder: (context, overview) {
        final member =
            userId == null ? null : findMember(overview.current, userId);
        if (member == null) {
          return _MemberPicker(
            overview: overview,
            onTap: (picked) =>
                context.push('/family/members?userId=${picked.userId}'),
          );
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.lg,
            AppSpacing.xl,
            AppSpacing.xl,
          ),
          children: <Widget>[
            MemberActionPanel(
              overview: overview,
              member: member,
              onClose: () => Navigator.of(context).maybePop(),
            ),
          ],
        );
      },
    );
  }
}

/// FIG.07 移除成员（路由直入版本；FIG.06 内用二次确认对话框）。
class RemoveMemberPage extends StatelessWidget {
  const RemoveMemberPage({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = int.tryParse(
      GoRouterState.of(context).uri.queryParameters['userId'] ?? '',
    );
    return FamilyGate(
      title: '移除成员',
      builder: (context, overview) {
        final member =
            userId == null ? null : findMember(overview.current, userId);
        if (member == null) {
          return _MemberPicker(
            overview: overview,
            removableOnly: true,
            onTap: (picked) =>
                context.push('/family/members/remove?userId=${picked.userId}'),
          );
        }
        return _RemoveMemberBody(member: member);
      },
    );
  }
}

/// FIG.08 转让管理员（路由直入版本；FIG.06 / 家庭设置中为底部弹层）。
class TransferAdminPage extends StatelessWidget {
  const TransferAdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    return FamilyGate(
      title: '转让管理员',
      builder: (context, overview) => ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.lg,
          AppSpacing.xl,
          AppSpacing.xl,
        ),
        children: <Widget>[
          TransferAdminPanel(
            overview: overview,
            onClose: () => Navigator.of(context).maybePop(),
          ),
        ],
      ),
    );
  }
}

/// FIG.09 退出家庭。
class LeaveFamilyPage extends StatelessWidget {
  const LeaveFamilyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return FamilyGate(
      title: '退出家庭',
      builder: (context, overview) => ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.lg,
          AppSpacing.xl,
          AppSpacing.xl,
        ),
        children: <Widget>[_LeaveFamilyBody(overview: overview)],
      ),
    );
  }
}

/// FIG.10 解散家庭。
class DissolveFamilyPage extends StatelessWidget {
  const DissolveFamilyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return FamilyGate(
      title: '解散家庭',
      builder: (context, overview) => ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.lg,
          AppSpacing.xl,
          AppSpacing.xl,
        ),
        children: <Widget>[DissolveFamilyPanel(overview: overview)],
      ),
    );
  }
}

class _MemberPicker extends StatelessWidget {
  const _MemberPicker({
    required this.overview,
    required this.onTap,
    this.removableOnly = false,
  });

  final FamilyOverview overview;
  final void Function(Member member) onTap;
  final bool removableOnly;

  @override
  Widget build(BuildContext context) {
    final members = overview.current.members
        .where((member) => !removableOnly || !member.isMe)
        .toList();
    return ListView(
      padding: const EdgeInsets.only(
        top: AppSpacing.lg,
        bottom: AppSpacing.xl,
      ),
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.sm,
          ),
          child: Text(
            '选择要操作的成员',
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        SectionCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: <Widget>[
              for (var i = 0; i < members.length; i++) ...<Widget>[
                if (i > 0) const Divider(height: 1, indent: 64),
                ListTile(
                  leading: MemberAvatar(member: members[i]),
                  title: Text(
                    members[i].displayName + (members[i].isMe ? '（我）' : ''),
                  ),
                  subtitle: Text(members[i].account),
                  trailing: RoleChip(role: members[i].role),
                  onTap: () => onTap(members[i]),
                ),
              ],
              if (members.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(AppSpacing.lg),
                  child: Text('没有可操作的成员'),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RemoveMemberBody extends ConsumerStatefulWidget {
  const _RemoveMemberBody({required this.member});

  final Member member;

  @override
  ConsumerState<_RemoveMemberBody> createState() => _RemoveMemberBodyState();
}

class _RemoveMemberBodyState extends ConsumerState<_RemoveMemberBody> {
  bool _busy = false;

  Future<void> _remove() async {
    if (_busy) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    final result = await ref
        .read(familyRepositoryProvider)
        .removeMember(widget.member.userId);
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
      SnackBar(content: Text('已移除 ${widget.member.displayName}')),
    );
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final member = widget.member;
    final textTheme = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      children: <Widget>[
        Text(
          '移除「${member.displayName}」？',
          style: textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          '${member.displayName}将立即失去本家庭访问权限，需重新用邀请码加入。'
          '其上传的照片与日记会保留在本家庭，创建者显示为「已移出成员」。',
          style: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
        ),
        const SizedBox(height: AppSpacing.xl),
        Row(
          children: <Widget>[
            Expanded(
              child: OutlinedButton(
                onPressed: _busy
                    ? null
                    : () => Navigator.of(context).maybePop(),
                child: const Text('取消'),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: FilledButton(
                onPressed: _busy ? null : _remove,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.danger,
                ),
                child: const Text('移除成员'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _LeaveFamilyBody extends ConsumerStatefulWidget {
  const _LeaveFamilyBody({required this.overview});

  final FamilyOverview overview;

  @override
  ConsumerState<_LeaveFamilyBody> createState() => _LeaveFamilyBodyState();
}

class _LeaveFamilyBodyState extends ConsumerState<_LeaveFamilyBody> {
  bool _busy = false;

  Future<void> _leave() async {
    if (_busy) return;
    setState(() => _busy = true);
    await leaveFamily(context, ref);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final family = widget.overview.current.family;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          '退出「${family.name}」？',
          style: textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          '退出后回到无家庭状态，可用邀请码重新加入。'
          '你上传的照片与日记保留在原家庭，其他人仍能查看。',
          style: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
        ),
        if (widget.overview.isAdmin) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          const InfoRow(
            label: '唯一管理员',
            value: '不能直接退出，需先转让或解散',
            valueColor: AppColors.danger,
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        Row(
          children: <Widget>[
            Expanded(
              child: OutlinedButton(
                onPressed: _busy
                    ? null
                    : () => Navigator.of(context).maybePop(),
                child: const Text('取消'),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: FilledButton(
                onPressed: _busy ? null : _leave,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.danger,
                ),
                child: const Text('退出家庭'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
