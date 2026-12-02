import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../core/session.dart';
import '../features/album/album_pages.dart';
import '../features/auth/login_page.dart';
import '../features/auth/register_page.dart';
import '../features/debug/debug_page.dart';
import '../features/diary/diary_pages.dart';
import '../features/family/family_pages.dart';
import '../features/me/me_pages.dart';
import '../features/pet/pet_pages.dart';
import '../features/recognize/recognize_pages.dart';

/// 全部 32 个原型页面的占位路由（FIG 编号与 designs/designs-index.md 对应）。
///
/// 守卫规则：
/// - 无 token → /login
/// - 有 token 无家庭 → /family/setup
/// - 有 token 有家庭 → /pets
/// - /debug 仅在 debug 构建注册，供验收辅助
class AppRouter {
  const AppRouter._();

  static const String login = '/login';
  static const String register = '/register';
  static const String debug = '/debug';
  static const String familySetup = '/family/setup';

  static GoRouter create(SessionController session) {
    return GoRouter(
      initialLocation: login,
      refreshListenable: session,
      redirect: (context, state) => _redirect(session.state, state),
      routes: <RouteBase>[
        GoRoute(
          path: login,
          builder: (context, state) => const LoginPage(),
        ),
        GoRoute(
          path: register,
          builder: (context, state) => const RegisterPage(),
        ),
        if (kDebugMode)
          GoRoute(
            path: debug,
            builder: (context, state) => const DebugPage(),
          ),

        // §3 家庭与成员
        GoRoute(
          path: familySetup,
          builder: (context, state) => const FamilySetupPage(),
        ),
        GoRoute(
          path: '/family/invite',
          builder: (context, state) => const InviteCodePage(),
        ),
        GoRoute(
          path: '/family/members',
          builder: (context, state) => const MemberActionPage(),
        ),
        GoRoute(
          path: '/family/members/remove',
          builder: (context, state) => const RemoveMemberPage(),
        ),
        GoRoute(
          path: '/family/members/transfer',
          builder: (context, state) => const TransferAdminPage(),
        ),
        GoRoute(
          path: '/family/leave',
          builder: (context, state) => const LeaveFamilyPage(),
        ),
        GoRoute(
          path: '/family/dissolve',
          builder: (context, state) => const DissolveFamilyPage(),
        ),

        // §4 宠物档案
        GoRoute(
          path: '/pets',
          builder: (context, state) => const PetListPage(),
        ),
        GoRoute(
          path: '/pets/new',
          builder: (context, state) => const PetCreatePage(),
        ),
        GoRoute(
          path: '/pets/switch',
          builder: (context, state) => const PetSwitchPage(),
        ),
        GoRoute(
          path: '/pets/:petId',
          builder: (context, state) => const PetDetailPage(),
        ),
        GoRoute(
          path: '/pets/:petId/edit',
          builder: (context, state) => const PetEditPage(),
        ),
        GoRoute(
          path: '/pets/:petId/readonly',
          builder: (context, state) => const PetReadonlyPage(),
        ),

        // §5 参考样本与识别
        GoRoute(
          path: '/pets/:petId/samples',
          builder: (context, state) => const SampleListPage(),
        ),
        GoRoute(
          path: '/pets/:petId/samples/insufficient',
          builder: (context, state) => const SampleInsufficientPage(),
        ),
        GoRoute(
          path: '/recognize/pick',
          builder: (context, state) => const RecognizePickPage(),
        ),
        GoRoute(
          path: '/recognize/crop',
          builder: (context, state) => const RecognizeCropPage(),
        ),
        GoRoute(
          path: '/recognize/confirm',
          builder: (context, state) => const RecognizeConfirmPage(),
        ),
        GoRoute(
          path: '/recognize/reject',
          builder: (context, state) => const RecognizeRejectPage(),
        ),

        // §6 成长照片
        GoRoute(
          path: '/pets/:petId/photos',
          builder: (context, state) => const AlbumTimelinePage(),
        ),
        GoRoute(
          path: '/photos/:photoId',
          builder: (context, state) => const PhotoDetailPage(),
        ),
        GoRoute(
          path: '/photos/:photoId/edit',
          builder: (context, state) => const PhotoEditPage(),
        ),
        GoRoute(
          path: '/photos/:photoId/delete',
          builder: (context, state) => const PhotoDeletePage(),
        ),
        GoRoute(
          path: '/upload/failed',
          builder: (context, state) => const UploadFailedPage(),
        ),

        // §7 成长日记
        GoRoute(
          path: '/pets/:petId/diaries',
          builder: (context, state) => const DiaryListPage(),
        ),
        GoRoute(
          path: '/diaries/new',
          builder: (context, state) => const DiaryCreatePage(),
        ),
        GoRoute(
          path: '/diaries/quick',
          builder: (context, state) => const DiaryQuickPage(),
        ),
        GoRoute(
          path: '/diaries/:diaryId',
          builder: (context, state) => const DiaryDetailPage(),
        ),
        GoRoute(
          path: '/diaries/:diaryId/delete',
          builder: (context, state) => const DiaryDeletePage(),
        ),

        // §8 我的
        GoRoute(
          path: '/me',
          builder: (context, state) => const MePage(),
        ),
      ],
    );
  }

  static String? _redirect(SessionState session, GoRouterState state) {
    final location = state.matchedLocation;
    if (kDebugMode && location == debug) return null;

    final isPublic = location == login || location == register;
    if (!session.hasToken) {
      return isPublic ? null : login;
    }
    if (isPublic) {
      return session.hasFamily ? '/pets' : familySetup;
    }
    if (!session.hasFamily) {
      return location == familySetup ? null : familySetup;
    }
    if (location == familySetup) return '/pets';
    return null;
  }
}
