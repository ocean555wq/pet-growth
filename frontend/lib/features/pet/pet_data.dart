import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/models/models.dart';

/// FIG.12 详情：单只宠物档案。
final petDetailProvider =
    FutureProvider.autoDispose.family<Pet, int>((ref, petId) async {
  final result = await ref.watch(petRepositoryProvider).detail(petId);
  final error = result.error;
  if (error != null) throw error;
  return result.requireData();
});

/// FIG.12 「最近的照片」：取时间轴第一页（最多 6 张）。
final recentPhotosProvider =
    FutureProvider.autoDispose.family<PhotoPage, int>((ref, petId) async {
  final result = await ref
      .watch(photoRepositoryProvider)
      .timeline(petId, page: 1, size: 6);
  final error = result.error;
  if (error != null) throw error;
  return result.requireData();
});

/// 展示用宠物标识。契约无 petCode 字段，这里仅由 id 派生。
String petCode(int petId) => 'PET-${petId.toString().padLeft(3, '0')}';

/// 出生日期 → 「约 X 岁 Y 个月」。为空时返回「未知」。
String petAgeLabel(DateTime? birthDate, {DateTime? now}) {
  if (birthDate == null) return '未知';
  final today = now ?? DateTime.now();
  if (birthDate.isAfter(today)) return '约 0 个月';
  var years = today.year - birthDate.year;
  var months = today.month - birthDate.month;
  if (today.day < birthDate.day) months -= 1;
  if (months < 0) {
    years -= 1;
    months += 12;
  }
  if (years <= 0) return '约 $months 个月';
  if (months == 0) return '约 $years 岁';
  return '约 $years 岁 $months 个月';
}
