import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_exception.dart';
import '../../core/widgets/error_retry_view.dart';
import 'family_data.dart';

/// 家庭相关页面的统一外壳：加载 / 失败重试 / 成功内容。
class FamilyGate extends ConsumerWidget {
  const FamilyGate({
    super.key,
    required this.title,
    required this.builder,
  });

  final String title;
  final Widget Function(BuildContext context, FamilyOverview overview) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overview = ref.watch(familyOverviewProvider);
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: overview.when(
        data: (data) => builder(context, data),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ErrorRetryView(
          message: error is ApiException
              ? error.userMessage
              : '加载家庭信息失败，请稍后重试',
          onRetry: () => ref.invalidate(familyOverviewProvider),
        ),
      ),
    );
  }
}
