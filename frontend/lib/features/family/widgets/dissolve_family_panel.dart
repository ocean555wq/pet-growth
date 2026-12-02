import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../app/theme.dart';
import '../../../core/widgets/app_sheet.dart';
import '../family_data.dart';

Future<void> showDissolveFamilySheet(
  BuildContext context,
  FamilyOverview overview,
) {
  return showAppSheet<void>(
    context,
    DissolveFamilyPanel(
      overview: overview,
      onClose: () => Navigator.of(context).pop(),
    ),
  );
}

/// FIG.10 解散家庭：输入家庭名称确认。
class DissolveFamilyPanel extends ConsumerStatefulWidget {
  const DissolveFamilyPanel({
    super.key,
    required this.overview,
    this.onClose,
  });

  final FamilyOverview overview;
  final VoidCallback? onClose;

  @override
  ConsumerState<DissolveFamilyPanel> createState() =>
      _DissolveFamilyPanelState();
}

class _DissolveFamilyPanelState extends ConsumerState<DissolveFamilyPanel> {
  late final TextEditingController _controller;
  bool _busy = false;
  String? _error;

  String get _familyName => widget.overview.current.family.name;

  bool get _matches => _controller.text.trim() == _familyName;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController()..addListener(_onChanged);
  }

  void _onChanged() => setState(() {});

  @override
  void dispose() {
    _controller
      ..removeListener(_onChanged)
      ..dispose();
    super.dispose();
  }

  Future<void> _dissolve() async {
    if (!_matches || _busy) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    final result = await ref
        .read(familyRepositoryProvider)
        .dissolve(_controller.text.trim());
    if (!mounted) return;
    setState(() => _busy = false);
    final error = result.error;
    if (error != null) {
      setState(() => _error = error.userMessage);
      return;
    }
    messenger.showSnackBar(const SnackBar(content: Text('家庭已解散')));
    ref.invalidate(familyOverviewProvider);
    widget.onClose?.call();
    await ref.read(sessionControllerProvider).updateFamily(null);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final memberCount = widget.overview.current.members.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          '解散家庭',
          style: textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.danger,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          '$memberCount 位成员都会回到无家庭状态。照片与日记不会立即删除，'
          '保留期以产品最终确认为准。',
          style: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
        ),
        const SizedBox(height: AppSpacing.lg),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Row(
            children: <Widget>[
              Text('家庭名称', style: textTheme.bodyLarge),
              const Spacer(),
              Text(
                _familyName,
                style: textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          controller: _controller,
          decoration: InputDecoration(
            labelText: '输入家庭名称确认',
            hintText: '请输入「$_familyName」',
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.danger.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Text(
            '解散后邀请码立即失效，无法通过任何方式回到本家庭。',
            style: textTheme.bodyMedium?.copyWith(color: AppColors.danger),
          ),
        ),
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
                onPressed: _matches && !_busy ? _dissolve : null,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.danger,
                ),
                child: const Text('确认解散'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
