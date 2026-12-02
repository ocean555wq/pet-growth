import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'app/providers.dart';
import 'app/router.dart';
import 'app/theme.dart';
import 'data/local/app_database.dart';
import 'data/local/secure_store.dart';
import 'features/album/album_data.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  Intl.defaultLocale = 'zh_CN';
  await initializeDateFormatting('zh_CN');

  final store = SecureStore();
  var snapshot = SessionSnapshot.empty;
  try {
    snapshot = await store.readSessionSnapshot();
  } catch (error) {
    debugPrint('读取本地会话失败，按未登录处理：$error');
  }

  final database = AppDatabase();
  try {
    await database.init();
  } catch (error) {
    debugPrint('本地数据库初始化失败：$error');
  }

  // 待上传队列只存在内存，进程重启后暂存文件已无引用，直接清理。
  try {
    await DeviceUploadFileStore().clearAll();
  } catch (error) {
    debugPrint('清理上传暂存失败：$error');
  }

  runApp(
    ProviderScope(
      overrides: <Override>[
        secureStoreProvider.overrideWithValue(store),
        initialSessionProvider.overrideWithValue(snapshot),
        appDatabaseProvider.overrideWithValue(database),
      ],
      child: const PetGrowthApp(),
    ),
  );
}

class PetGrowthApp extends ConsumerStatefulWidget {
  const PetGrowthApp({super.key});

  @override
  ConsumerState<PetGrowthApp> createState() => _PetGrowthAppState();
}

class _PetGrowthAppState extends ConsumerState<PetGrowthApp> {
  late final GoRouter _router =
      AppRouter.create(ref.read(sessionControllerProvider));

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: '宠物成长记录',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: _router,
    );
  }
}
