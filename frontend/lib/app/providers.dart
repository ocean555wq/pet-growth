import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/api_client.dart';
import '../core/error_code.dart';
import '../core/session.dart';
import '../data/local/app_database.dart';
import '../data/local/secure_store.dart';
import '../data/models/models.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/config_repository.dart';
import '../data/repositories/diary_repository.dart';
import '../data/repositories/family_repository.dart';
import '../data/repositories/pet_repository.dart';
import '../data/repositories/photo_repository.dart';
import '../data/repositories/sample_repository.dart';
import 'env.dart';

/// `main.dart` 启动时读到的会话快照，覆盖后供 [SessionController] 使用。
final initialSessionProvider = Provider<SessionSnapshot>(
  (ref) => SessionSnapshot.empty,
);

final secureStoreProvider = Provider<SecureStore>((ref) => SecureStore());

final appDatabaseProvider = Provider<AppDatabase>((ref) => AppDatabase());

final sessionControllerProvider =
    ChangeNotifierProvider<SessionController>((ref) {
  return SessionController(
    store: ref.watch(secureStoreProvider),
    initial: ref.watch(initialSessionProvider),
  );
});

/// 会话 / 家庭失效的一次性提示（10004、20007、20008）。
/// 登录页与家庭 setup 页展示后立即清空，避免重复弹出。
final sessionNoticeProvider = StateProvider<String?>((ref) => null);

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(
    baseUrl: Env.apiBase,
    store: ref.watch(secureStoreProvider),
    useMock: Env.useMock,
    onAuthLost: (code) async {
      if (code == ErrorCode.accountDisabled) {
        ref.read(sessionNoticeProvider.notifier).state = '账号已停用，已退出登录';
      }
      await ref.read(sessionControllerProvider).expire();
    },
    onFamilyLost: (code) async {
      ref.read(sessionNoticeProvider.notifier).state =
          code == ErrorCode.familyDissolved ? '家庭已解散，已退出家庭' : '你已被移出或已退出家庭';
      await ref.read(sessionControllerProvider).updateFamily(null);
    },
  );
});

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => RemoteAuthRepository(ref.watch(apiClientProvider)),
);

final familyRepositoryProvider = Provider<FamilyRepository>(
  (ref) => RemoteFamilyRepository(ref.watch(apiClientProvider)),
);

final petRepositoryProvider = Provider<PetRepository>(
  (ref) => RemotePetRepository(ref.watch(apiClientProvider)),
);

final sampleRepositoryProvider = Provider<SampleRepository>(
  (ref) => RemoteSampleRepository(ref.watch(apiClientProvider)),
);

final photoRepositoryProvider = Provider<PhotoRepository>(
  (ref) => RemotePhotoRepository(ref.watch(apiClientProvider)),
);

final diaryRepositoryProvider = Provider<DiaryRepository>(
  (ref) => RemoteDiaryRepository(ref.watch(apiClientProvider)),
);

final configRepositoryProvider = Provider<ConfigRepository>(
  (ref) => RemoteConfigRepository(ref.watch(apiClientProvider)),
);

/// 相册 / 日记 Tab 共用的当前宠物；由宠物列表写入。
final currentPetIdProvider = StateProvider<int?>((ref) => null);

/// 本次会话最近生成的邀请码明文。
/// 契约 V1.3 只在生成时返回一次，服务端不存明文，因此这里仅保存在内存中。
final lastInviteCodeProvider = StateProvider<InviteCode?>((ref) => null);
