import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/env.dart';
import '../../app/providers.dart';
import '../../app/router.dart';
import '../../core/mock/mock_control.dart';
import '../../core/mock/mock_store.dart';
import '../../data/models/models.dart';

/// 骨架期验收辅助面板，上线前删除。
class DebugPage extends ConsumerStatefulWidget {
  const DebugPage({super.key});

  @override
  ConsumerState<DebugPage> createState() => _DebugPageState();
}

class _DebugPageState extends ConsumerState<DebugPage> {
  bool _busy = false;

  void _toast(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _run(Future<String> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    String text;
    try {
      text = await action();
    } catch (error) {
      text = '操作异常：$error';
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (!mounted) return;
    _toast(text);
  }

  Future<String> _mockLogin({
    required String account,
    required String password,
    required String label,
  }) async {
    final result = await ref.read(authRepositoryProvider).login(
          account: account,
          password: password,
        );
    final error = result.error;
    if (error != null) return '${error.code} ${error.userMessage}';
    await ref.read(sessionControllerProvider).applyLogin(result.requireData());
    return '$label 成功';
  }

  Future<String> _registerNoFamily() async {
    final suffix = DateTime.now().millisecondsSinceEpoch % 100000000;
    final result = await ref.read(authRepositoryProvider).register(
          account: '137$suffix',
          password: 'abc12345',
          nickname: '无家庭用户',
        );
    final error = result.error;
    if (error != null) return '${error.code} ${error.userMessage}';
    await ref.read(sessionControllerProvider).applyLogin(result.requireData());
    return '注册成功（无家庭），应跳转 /family/setup';
  }

  Future<String> _wrongPassword() async {
    final result = await ref.read(authRepositoryProvider).login(
          account: '13800001111',
          password: 'abcdefg1',
        );
    final error = result.error;
    if (error != null) return '${error.code} ${error.userMessage}';
    return '意外成功，请检查 Mock 数据';
  }

  Future<String> _testSilentRefresh() async {
    MockControl.expireAccessOnce();
    final result = await ref.read(petRepositoryProvider).list();
    final error = result.error;
    if (error != null) return '刷新失败：${error.code} ${error.userMessage}';
    return '静默刷新并通过重放拿到 ${result.requireData().length} 只宠物';
  }

  Future<String> _logout() async {
    await ref.read(sessionControllerProvider).logout();
    return '已登出，本地令牌已清空';
  }

  Future<String> _disableSelf() async {
    final userId = ref.read(sessionControllerProvider).state.userId;
    if (userId == null) return '未登录';
    MockStore.instance.disableUserForTest(userId);
    final result = await ref.read(petRepositoryProvider).list();
    final error = result.error;
    if (error == null) return '停用后请求意外成功，请检查 Mock';
    return '已停用 #$userId，请求返回 ${error.code} ${error.userMessage}';
  }

  Future<String> _removeSelfMembership() async {
    final userId = ref.read(sessionControllerProvider).state.userId;
    if (userId == null) return '未登录';
    MockStore.instance.removeMembershipForTest(userId);
    final result = await ref.read(petRepositoryProvider).list();
    final error = result.error;
    if (error == null) return '移出后请求意外成功，请检查 Mock';
    return '已移出 #$userId，请求返回 ${error.code} ${error.userMessage}';
  }

  Future<FamilyCurrent?> _readFamily() async {
    final result = await ref.read(familyRepositoryProvider).current();
    final error = result.error;
    if (error != null) {
      _toast('${error.code} ${error.userMessage}');
      return null;
    }
    final current = result.requireData();
    if (current == null) _toast('当前账号没有家庭');
    return current;
  }

  Future<Member?> _pickMember({required bool excludeMe}) async {
    final current = await _readFamily();
    if (current == null || !mounted) return null;
    final candidates =
        current.members.where((m) => !excludeMe || !m.isMe).toList();
    if (candidates.isEmpty) {
      _toast('没有可选成员');
      return null;
    }
    return showDialog<Member>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('选择成员'),
        children: <Widget>[
          for (final member in candidates)
            SimpleDialogOption(
              onPressed: () => Navigator.of(context).pop(member),
              child: Text(
                '${member.displayName}（${member.role}） #${member.userId}',
              ),
            ),
        ],
      ),
    );
  }

  Future<String> _removeMember() async {
    final member = await _pickMember(excludeMe: true);
    if (member == null) return '未选择成员';
    final result =
        await ref.read(familyRepositoryProvider).removeMember(member.userId);
    final error = result.error;
    if (error != null) return '${error.code} ${error.userMessage}';
    await _readFamily();
    return '已移除 ${member.displayName}，其后续请求应返回 20008';
  }

  Future<String> _transferAdmin() async {
    final member = await _pickMember(excludeMe: true);
    if (member == null) return '未选择成员';
    final result =
        await ref.read(familyRepositoryProvider).transferAdmin(member.userId);
    final error = result.error;
    if (error != null) return '${error.code} ${error.userMessage}';
    await _readFamily();
    return '已转让给 ${member.displayName}，当前身份变为 MEMBER（保持登录）';
  }

  Future<String> _leaveFamily() async {
    final result = await ref.read(familyRepositoryProvider).leave();
    final error = result.error;
    if (error != null) return '${error.code} ${error.userMessage}';
    await ref.read(sessionControllerProvider).updateFamily(null);
    return '已退出家庭，本地家庭上下文已清空';
  }

  Future<String> _dissolveFamily() async {
    final current = await _readFamily();
    if (current == null || !mounted) return '未取到家庭信息';
    final confirmName =
        await showDebugDissolveDialog(context, current.family.name);
    if (confirmName == null) return '已取消';
    final result = await ref.read(familyRepositoryProvider).dissolve(confirmName);
    final error = result.error;
    if (error != null) return '${error.code} ${error.userMessage}';
    await ref.read(sessionControllerProvider).updateFamily(null);
    return '家庭已解散，本地家庭上下文已清空';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('调试面板（临时）')),
      body: ListView(
        children: <Widget>[
          const _SectionTitle('环境'),
          ListTile(
            key: const Key('debug-data-source'),
            title: Text(
              Env.useMock ? '数据源：Mock（USE_MOCK=true）' : '数据源：真实后端（USE_MOCK=false）',
            ),
            subtitle: Text('API_BASE=${Env.apiBase}'),
          ),
          const Divider(),
          const _SectionTitle('会话'),
          ListTile(
            title: const Text('Mock 登录：小林（ADMIN）'),
            subtitle: const Text('13800001111 / abc12345'),
            onTap: _busy
                ? null
                : () => _run(() => _mockLogin(
                      account: '13800001111',
                      password: 'abc12345',
                      label: '管理员登录',
                    )),
          ),
          ListTile(
            title: const Text('Mock 登录：阿May（MEMBER）'),
            subtitle: const Text('13900002222 / abc12345'),
            onTap: _busy
                ? null
                : () => _run(() => _mockLogin(
                      account: '13900002222',
                      password: 'abc12345',
                      label: '成员登录',
                    )),
          ),
          ListTile(
            title: const Text('注册无家庭账号并登录'),
            onTap: _busy ? null : () => _run(_registerNoFamily),
          ),
          ListTile(
            title: const Text('错误密码登录'),
            subtitle: const Text('应弹出 10002 中文提示'),
            onTap: _busy ? null : () => _run(_wrongPassword),
          ),
          const Divider(),
          const _SectionTitle('令牌'),
          ListTile(
            title: const Text('强制 access token 过期一次'),
            subtitle: const Text('下一次受保护请求应静默刷新并重放'),
            onTap: _busy ? null : () => _run(_testSilentRefresh),
          ),
          ListTile(
            title: const Text('登出并清空本地会话'),
            onTap: _busy ? null : () => _run(_logout),
          ),
          const Divider(),
          const _SectionTitle('家庭（AT-08，目标成员从当前家庭选择）'),
          ListTile(
            title: const Text('移除成员（ADMIN）'),
            subtitle: const Text('被移除者令牌保持有效，但后续请求返回 20008'),
            onTap: _busy ? null : () => _run(_removeMember),
          ),
          ListTile(
            title: const Text('转让管理员（ADMIN）'),
            subtitle: const Text('双方保持登录，角色以成员关系为准'),
            onTap: _busy ? null : () => _run(_transferAdmin),
          ),
          ListTile(
            title: const Text('退出家庭'),
            subtitle: const Text('唯一管理员会被 20004 拒绝'),
            onTap: _busy ? null : () => _run(_leaveFamily),
          ),
          ListTile(
            title: const Text('解散家庭（ADMIN）'),
            subtitle: const Text('输入家庭名称确认，成员后续请求返回 20007'),
            onTap: _busy ? null : () => _run(_dissolveFamily),
          ),
          const Divider(),
          const _SectionTitle('会话失效（F-4 验收）'),
          ListTile(
            key: const Key('debug-disable-self'),
            title: const Text('停用当前账号（10004）'),
            subtitle: const Text('拦截器清会话并跳登录，登录页显示停用提示'),
            onTap: _busy ? null : () => _run(_disableSelf),
          ),
          ListTile(
            key: const Key('debug-remove-self'),
            title: const Text('模拟被移出家庭（20008）'),
            subtitle: const Text('令牌保留但家庭上下文清空，跳 setup 显示提示'),
            onTap: _busy ? null : () => _run(_removeSelfMembership),
          ),
          const Divider(),
          const _SectionTitle('上传（E 步验收）'),
          ListTile(
            title: const Text('下次上传失败一次'),
            subtitle: const Text('下一次上传返回 422 50201，用于验证 FIG.27'),
            onTap: () {
              MockControl.failNextUploadOnce();
              _toast('已设置：下一次上传返回 50201');
            },
          ),
          const Divider(),
          const _SectionTitle('路由（示例 ID：宠物 101 / 照片 9001 / 日记 7001）'),
          for (final entry in _routeEntries)
            ListTile(
              dense: true,
              title: Text(entry.$2),
              subtitle: Text(entry.$1),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(entry.$1),
            ),
        ],
      ),
    );
  }
}

/// 解散确认对话框。控制器由 State 持有：pop 后路由仍需播放退场动画，
/// 期间 TextField 会重建；若在外部提前 dispose 会触发
/// "TextEditingController was used after being disposed" 并级联到框架断言。
Future<String?> showDebugDissolveDialog(
    BuildContext context, String familyName) {
  return showDialog<String>(
    context: context,
    builder: (context) => _DissolveDialog(familyName: familyName),
  );
}

class _DissolveDialog extends StatefulWidget {
  const _DissolveDialog({required this.familyName});

  final String familyName;

  @override
  State<_DissolveDialog> createState() => _DissolveDialogState();
}

class _DissolveDialogState extends State<_DissolveDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('解散家庭'),
      content: TextField(
        controller: _controller,
        decoration: InputDecoration(
          labelText: '输入家庭名称：${widget.familyName}',
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: const Text('确认解散'),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(text, style: Theme.of(context).textTheme.titleSmall),
    );
  }
}

/// 32 个原型页面的可导航路径。
const List<(String, String)> _routeEntries = <(String, String)>[
  (AppRouter.login, 'FIG.01 登录'),
  (AppRouter.register, 'FIG.02 注册'),
  (AppRouter.familySetup, 'FIG.03 家庭创建/加入'),
  ('/pets', 'FIG.04 家庭空间·宠物列表'),
  ('/family/invite', 'FIG.05 邀请码'),
  ('/family/members', 'FIG.06 成员操作'),
  ('/family/members/remove', 'FIG.07 移除成员'),
  ('/family/members/transfer', 'FIG.08 转让管理员'),
  ('/family/leave', 'FIG.09 退出家庭'),
  ('/family/dissolve', 'FIG.10 解散家庭'),
  ('/me', 'FIG.11 我的'),
  ('/pets/101', 'FIG.12 宠物档案页'),
  ('/pets/new', 'FIG.13 添加宠物'),
  ('/pets/101/edit', 'FIG.14 编辑宠物'),
  ('/pets/101/readonly', 'FIG.15 只读档案'),
  ('/pets/switch', 'FIG.16 切换宠物'),
  ('/pets/101/samples', 'FIG.17 参考样本'),
  ('/pets/101/samples/insufficient', 'FIG.18 样本不足'),
  ('/recognize/pick', 'FIG.19 选择照片'),
  ('/recognize/crop', 'FIG.20 裁剪'),
  ('/recognize/confirm', 'FIG.21 识别确认'),
  ('/recognize/reject', 'FIG.22 识别拒绝'),
  ('/pets/101/photos', 'FIG.23 时间轴'),
  ('/photos/9001', 'FIG.24 照片详情'),
  ('/photos/9001/edit', 'FIG.25 编辑照片'),
  ('/photos/9001/delete', 'FIG.26 删除照片'),
  ('/upload/failed', 'FIG.27 上传失败'),
  ('/pets/101/diaries', 'FIG.28 成长日记列表'),
  ('/diaries/new', 'FIG.29 写日记'),
  ('/diaries/7001', 'FIG.30 日记详情'),
  ('/diaries/quick', 'FIG.31 快速记录'),
  ('/diaries/7001/delete', 'FIG.32 删除日记'),
];
