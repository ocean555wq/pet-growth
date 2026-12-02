import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import 'family_data.dart';

/// 退出家庭：成功后清家庭上下文，路由守卫回到 `/family/setup`。
Future<void> leaveFamily(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final result = await ref.read(familyRepositoryProvider).leave();
  final error = result.error;
  if (error != null) {
    messenger.showSnackBar(
      SnackBar(content: Text(error.userMessage)),
    );
    return;
  }
  ref.invalidate(familyOverviewProvider);
  ref.read(lastInviteCodeProvider.notifier).state = null;
  ref.read(currentPetIdProvider.notifier).state = null;
  await ref.read(sessionControllerProvider).updateFamily(null);
  messenger.showSnackBar(const SnackBar(content: Text('已退出家庭')));
}
