import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pet_growth_app/core/widgets/placeholder_page.dart';

void main() {
  testWidgets('占位页渲染标题与 FIG 编号', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: PlaceholderPage(title: '家庭空间 · 宠物列表', fig: 'FIG.04'),
      ),
    );

    expect(find.text('家庭空间 · 宠物列表'), findsOneWidget);
    expect(find.text('占位页 · FIG.04'), findsOneWidget);
  });
}
