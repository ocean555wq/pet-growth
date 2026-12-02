import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';

enum AppTab { family, album, diary, me }

/// 家庭 / 相册 / 日记 / 我的 四栏底部导航（FIG.04、FIG.11）。
///
/// 相册与日记需要当前宠物；未选择宠物时回到家庭页。
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.current,
    this.petId,
  });

  final AppTab current;
  final int? petId;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Container(
        height: 64,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: AppColors.text.withValues(alpha: 0.06),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: <Widget>[
            _NavItem(
              tab: AppTab.family,
              label: '家庭',
              icon: Icons.home_outlined,
              activeIcon: Icons.home_rounded,
              current: current,
              onTap: _go,
            ),
            _NavItem(
              tab: AppTab.album,
              label: '相册',
              icon: Icons.photo_library_outlined,
              activeIcon: Icons.photo_library_rounded,
              current: current,
              onTap: _go,
            ),
            _NavItem(
              tab: AppTab.diary,
              label: '日记',
              icon: Icons.edit_note_outlined,
              activeIcon: Icons.edit_note_rounded,
              current: current,
              onTap: _go,
            ),
            _NavItem(
              tab: AppTab.me,
              label: '我的',
              icon: Icons.person_outline_rounded,
              activeIcon: Icons.person_rounded,
              current: current,
              onTap: _go,
            ),
          ],
        ),
      ),
    );
  }

  void _go(BuildContext context, AppTab tab) {
    final location = switch (tab) {
      AppTab.family => '/pets',
      AppTab.album => petId == null ? '/pets' : '/pets/$petId/photos',
      AppTab.diary => petId == null ? '/pets' : '/pets/$petId/diaries',
      AppTab.me => '/me',
    };
    context.go(location);
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.tab,
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.current,
    required this.onTap,
  });

  final AppTab tab;
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final AppTab current;
  final void Function(BuildContext, AppTab) onTap;

  @override
  Widget build(BuildContext context) {
    final selected = tab == current;
    final color = selected ? AppColors.primary : AppColors.textMuted;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: () => onTap(context, tab),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(selected ? activeIcon : icon, size: 22, color: color),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
