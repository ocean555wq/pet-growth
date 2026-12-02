import 'package:flutter/material.dart';

/// 骨架期占位页：只允许 Scaffold + 标题（返回键由 AppBar 自动提供）。
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({
    super.key,
    required this.title,
    required this.fig,
  });

  final String title;
  final String fig;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Text(
          '占位页 · $fig',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
    );
  }
}
