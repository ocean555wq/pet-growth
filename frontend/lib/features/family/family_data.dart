import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/providers.dart';
import '../../core/api_exception.dart';
import '../../core/error_code.dart';
import '../../data/models/models.dart';

/// 家庭空间需要的两组数据：`/families/current` + `/pets`。
class FamilyOverview {
  const FamilyOverview({required this.current, required this.pets});

  final FamilyCurrent current;
  final List<Pet> pets;

  bool get isAdmin => current.myRole == 'ADMIN';

  Member? get me {
    for (final member in current.members) {
      if (member.isMe) return member;
    }
    return null;
  }
}

final familyOverviewProvider =
    FutureProvider.autoDispose<FamilyOverview>((ref) async {
  final familyFuture = ref.watch(familyRepositoryProvider).current();
  final petsFuture = ref.watch(petRepositoryProvider).list();
  final familyResult = await familyFuture;
  final familyError = familyResult.error;
  if (familyError != null) throw familyError;
  final current = familyResult.requireData();
  if (current == null) {
    throw const ApiException(code: ErrorCode.noFamily);
  }
  final petsResult = await petsFuture;
  final petsError = petsResult.error;
  if (petsError != null) throw petsError;
  return FamilyOverview(current: current, pets: petsResult.requireData());
});

final DateFormat _monthFormat = DateFormat('yyyy.MM');
final DateFormat _dayFormat = DateFormat('yyyy.MM.dd');
final DateFormat _minuteFormat = DateFormat('yyyy-MM-dd HH:mm');

String roleLabel(String role) => role == 'ADMIN' ? '管理员' : '成员';

String memberInitial(String displayName) {
  if (displayName.isEmpty) return '?';
  return String.fromCharCode(displayName.runes.first);
}

String formatMonth(DateTime value) => _monthFormat.format(value);

String formatDay(DateTime value) => _dayFormat.format(value);

String formatMinute(DateTime value) => _minuteFormat.format(value);

String petSubtitle(Pet pet) {
  final parts = <String>[
    pet.type,
    if (pet.breed != null && pet.breed!.isNotEmpty) pet.breed!,
    if (pet.birthDate != null) formatDay(pet.birthDate!),
  ];
  return parts.isEmpty ? '暂无档案' : parts.join(' · ');
}

Member? findMember(FamilyCurrent current, int userId) {
  for (final member in current.members) {
    if (member.userId == userId) return member;
  }
  return null;
}
