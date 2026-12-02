import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_sheet.dart';
import '../family_actions.dart';
import '../family_data.dart';
import 'dissolve_family_panel.dart';
import 'family_dialogs.dart';
import 'invite_code_panel.dart';
import 'transfer_admin_panel.dart';

Future<void> showFamilySettingsSheet(
  BuildContext context,
  FamilyOverview overview,
) {
  return showAppSheet<void>(
    context,
    _FamilySettingsSheet(
      overview: overview,
      hostContext: context,
      onClose: () => Navigator.of(context).pop(),
    ),
  );
}

class _FamilySettingsSheet extends ConsumerWidget {
  const _FamilySettingsSheet({
    required this.overview,
    required this.hostContext,
    required this.onClose,
  });

  final FamilyOverview overview;
  final BuildContext hostContext;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final family = overview.current.family;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          '家庭设置',
          style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '${family.name} · 我是${roleLabel(overview.current.myRole)}',
          style: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
        ),
        const SizedBox(height: AppSpacing.lg),
        Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.person_add_alt_1_outlined),
                title: const Text('邀请家人加入'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  onClose();
                  showInviteSheet(hostContext, overview);
                },
              ),
              if (overview.isAdmin) ...<Widget>[
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: const Icon(Icons.swap_horiz_rounded),
                  title: const Text('转让管理员'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    onClose();
                    showTransferAdminSheet(hostContext, overview);
                  },
                ),
              ],
              const Divider(height: 1, indent: 56),
              ListTile(
                leading: const Icon(
                  Icons.logout_rounded,
                  color: AppColors.danger,
                ),
                title: const Text(
                  '退出家庭',
                  style: TextStyle(color: AppColors.danger),
                ),
                onTap: () async {
                  onClose();
                  final confirmed =
                      await showLeaveFamilyDialog(hostContext, family.name);
                  if (confirmed == true && hostContext.mounted) {
                    await leaveFamily(hostContext, ref);
                  }
                },
              ),
              if (overview.isAdmin) ...<Widget>[
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: const Icon(
                    Icons.delete_forever_outlined,
                    color: AppColors.danger,
                  ),
                  title: const Text(
                    '解散家庭',
                    style: TextStyle(color: AppColors.danger),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    onClose();
                    showDissolveFamilySheet(hostContext, overview);
                  },
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          '退出与解散在家庭设置中。家庭始终保留一名管理员。',
          style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
        ),
        const SizedBox(height: AppSpacing.xl),
        OutlinedButton(onPressed: onClose, child: const Text('取消')),
      ],
    );
  }
}
