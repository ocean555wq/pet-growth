import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../data/models/models.dart';
import '../family_data.dart';

/// 家庭空间里的白色圆角信息卡。
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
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
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class RoleChip extends StatelessWidget {
  const RoleChip({super.key, required this.role});

  final String role;

  @override
  Widget build(BuildContext context) {
    final admin = role == 'ADMIN';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: admin ? AppColors.primarySoft : AppColors.divider,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        roleLabel(role),
        style: TextStyle(
          fontSize: AppFontSize.caption,
          fontWeight: FontWeight.w600,
          color: admin ? AppColors.primary : AppColors.textMuted,
        ),
      ),
    );
  }
}

class MemberAvatar extends StatelessWidget {
  const MemberAvatar({
    super.key,
    required this.member,
    this.radius = 22,
  });

  final Member member;
  final double radius;

  static const List<(Color, Color)> _palette = <(Color, Color)>[
    (AppColors.primarySoft, AppColors.primary),
    (Color(0xFFE4EEE4), AppColors.success),
    (AppColors.divider, AppColors.textMuted),
  ];

  @override
  Widget build(BuildContext context) {
    final (background, foreground) =
        _palette[member.userId % _palette.length];
    return CircleAvatar(
      radius: radius,
      backgroundColor: background,
      child: Text(
        memberInitial(member.displayName),
        style: TextStyle(
          fontSize: radius * 0.8,
          fontWeight: FontWeight.w600,
          color: foreground,
        ),
      ),
    );
  }
}

/// 表单/说明中的「标签 + 值」行。
class InfoRow extends StatelessWidget {
  const InfoRow({
    super.key,
    required this.label,
    required this.value,
    this.labelWidth = 88,
    this.valueColor,
  });

  final String label;
  final String value;
  final double labelWidth;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: labelWidth,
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
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: valueColor ?? AppColors.text),
          ),
        ),
      ],
    );
  }
}

class RecognizeBadge extends StatelessWidget {
  const RecognizeBadge({super.key, required this.recognizable});

  final bool recognizable;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: recognizable
            ? AppColors.success.withValues(alpha: 0.14)
            : AppColors.divider,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        recognizable ? '识别样本已达门槛' : '仅手动归档',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: recognizable ? AppColors.success : AppColors.textMuted,
        ),
      ),
    );
  }
}
