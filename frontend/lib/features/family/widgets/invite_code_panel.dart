import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../app/theme.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../data/models/models.dart';
import '../family_data.dart';

Future<void> showInviteSheet(
  BuildContext context,
  FamilyOverview overview,
) {
  return showAppSheet<void>(
    context,
    InviteCodePanel(
      overview: overview,
      onClose: () => Navigator.of(context).pop(),
    ),
  );
}

/// FIG.05 生成邀请码弹层。
///
/// 契约 V1.3：明文只在 `POST /families/invite-code` 时返回一次，
/// `/families/current` 不含邀请码，因此这里把结果缓存在
/// [lastInviteCodeProvider]，供本次会话内的弹层与 FIG.04 复用。
class InviteCodePanel extends ConsumerStatefulWidget {
  const InviteCodePanel({
    super.key,
    required this.overview,
    this.onClose,
  });

  final FamilyOverview overview;
  final VoidCallback? onClose;

  @override
  ConsumerState<InviteCodePanel> createState() => _InviteCodePanelState();
}

class _InviteCodePanelState extends ConsumerState<InviteCodePanel> {
  bool _busy = false;
  String? _error;

  bool get _isAdmin => widget.overview.isAdmin;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _ensureCode());
  }

  void _ensureCode() {
    if (!mounted || !_isAdmin) return;
    final cached = ref.read(lastInviteCodeProvider);
    if (cached != null && cached.expiresAt.isAfter(DateTime.now())) return;
    _generate(silent: true);
  }

  Future<void> _generate({required bool silent}) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final result =
        await ref.read(familyRepositoryProvider).regenerateInviteCode();
    if (!mounted) return;
    setState(() => _busy = false);
    final error = result.error;
    if (error != null) {
      setState(() => _error = error.userMessage);
      return;
    }
    ref.read(lastInviteCodeProvider.notifier).state = result.requireData();
    if (!silent) {
      _toast('邀请码已刷新，旧码立即失效');
    }
  }

  Future<void> _copy() async {
    final code = ref.read(lastInviteCodeProvider)?.inviteCode;
    if (code == null) return;
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: code));
    if (!mounted) return;
    messenger.showSnackBar(
      const SnackBar(content: Text('邀请码已复制，发给家人即可加入')),
    );
    widget.onClose?.call();
  }

  void _toast(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final invite = ref.watch(lastInviteCodeProvider);
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          '邀请家人加入',
          style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          '仅管理员可生成邀请码。对方用邀请码加入后，会看到本家庭全部宠物、相册与日记。',
          style: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
        ),
        const SizedBox(height: AppSpacing.xl),
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: _buildCodeArea(context, invite),
        ),
        const SizedBox(height: AppSpacing.lg),
        _MetaRow(
          label: '有效期',
          value: invite == null
              ? '生成后 7 天内有效 · 可用 5 次'
              : '${formatMinute(invite.expiresAt)} 前 · 剩余 ${invite.remainingUses} 次',
        ),
        const SizedBox(height: AppSpacing.xs),
        const _MetaRow(label: '权限', value: '仅管理员可生成邀请码'),
        if (_error != null) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          Text(
            _error!,
            style: textTheme.bodySmall?.copyWith(color: AppColors.danger),
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        _buildActions(context, invite),
      ],
    );
  }

  Widget _buildCodeArea(BuildContext context, InviteCode? invite) {
    if (!_isAdmin) {
      return Row(
        children: <Widget>[
          const Icon(Icons.lock_outline, size: 18, color: AppColors.textMuted),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              '普通成员不能生成邀请码，请联系家庭管理员获取。',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppColors.textMuted),
            ),
          ),
        ],
      );
    }
    if (invite == null) {
      return Row(
        children: <Widget>[
          Expanded(
            child: Text(
              _busy ? '正在生成邀请码…' : '邀请码待生成',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          if (_busy)
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          '邀请码',
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(color: AppColors.textMuted),
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                invite.inviteCode,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 4,
                  color: AppColors.primary,
                ),
              ),
            ),
            IconButton(
              tooltip: '复制邀请码',
              onPressed: _copy,
              icon: const Icon(Icons.copy_rounded, size: 20),
              color: AppColors.primary,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActions(BuildContext context, InviteCode? invite) {
    if (!_isAdmin) {
      return OutlinedButton(
        onPressed: () => Navigator.of(context).maybePop(),
        child: const Text('返回'),
      );
    }
    final hasCode = invite != null;
    return Row(
      children: <Widget>[
        Expanded(
          child: OutlinedButton(
            onPressed: widget.onClose ?? () => Navigator.of(context).maybePop(),
            child: Text(widget.onClose == null ? '返回' : '取消'),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: FilledButton(
            onPressed: _busy
                ? null
                : hasCode
                    ? _copy
                    : () => _generate(silent: false),
            child: Text(
              hasCode
                  ? (widget.onClose == null ? '复制邀请码' : '发送邀请')
                  : '生成邀请码',
            ),
          ),
        ),
      ],
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 68,
          child: Text(
            label,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: AppColors.textMuted),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}
