import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pet_growth_app/features/debug/debug_page.dart';

/// 回归：解散对话框关闭后路由仍播放退场动画，期间 TextField 重建。
/// 曾因在 showDialog 返回后立刻 dispose 控制器，触发
/// "TextEditingController was used after being disposed"，并级联到
/// '_dependents.isEmpty' 框架断言（红屏）。
void main() {
  testWidgets('确认解散返回输入值，退场期间无异常', (tester) async {
    String? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: FilledButton(
                onPressed: () async {
                  result = await showDebugDissolveDialog(context, '小院一家');
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('输入家庭名称：小院一家'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'wrongname');
    await tester.pump();
    await tester.tap(find.text('确认解散'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(result, 'wrongname');
  });

  testWidgets('取消返回 null，退场期间无异常', (tester) async {
    String? result = 'sentinel';
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: FilledButton(
                onPressed: () async {
                  result = await showDebugDissolveDialog(context, '小院一家');
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(result, isNull);
  });
}
