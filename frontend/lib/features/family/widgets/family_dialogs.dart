import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../data/models/models.dart';

/// FIG.07 移除成员二次确认。
Future<bool?> showRemoveMemberDialog(
  BuildContext context,
  Member member,
) {
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text('移除「${member.displayName}」？'),
      content: Text(
        '${member.displayName} 将立即失去本家庭访问权限，需重新用邀请码加入。'
        '其上传的照片与日记会保留在本家庭，创建者显示为「已移出成员」。',
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('取消'),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          style: TextButton.styleFrom(foregroundColor: AppColors.danger),
          child: const Text('移除成员'),
        ),
      ],
    ),
  );
}

/// FIG.09 退出家庭二次确认。
Future<bool?> showLeaveFamilyDialog(
  BuildContext context,
  String familyName,
) {
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text('退出「$familyName」？'),
      content: const Text(
        '退出后回到无家庭状态，可用邀请码重新加入。'
        '你上传的照片与日记保留在原家庭，其他人仍能查看。',
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('取消'),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          style: TextButton.styleFrom(foregroundColor: AppColors.danger),
          child: const Text('退出家庭'),
        ),
      ],
    ),
  );
}
