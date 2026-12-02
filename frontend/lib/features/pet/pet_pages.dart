import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/api_exception.dart';
import '../../core/error_code.dart';
import '../../core/widgets/app_bottom_nav.dart';
import '../../core/widgets/error_retry_view.dart';
import '../../data/models/json_converters.dart';
import '../../data/models/models.dart';
import '../family/family_data.dart';
import '../family/widgets/family_settings_sheet.dart';
import '../family/widgets/family_widgets.dart';
import '../family/widgets/invite_code_panel.dart';
import '../family/widgets/member_action_panel.dart';
import 'pet_data.dart';
import 'widgets/pet_form_fields.dart';
import 'widgets/pet_profile_view.dart';

/// FIG.04 家庭空间 · 宠物列表。
class PetListPage extends ConsumerWidget {
  const PetListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overview = ref.watch(familyOverviewProvider);
    final data = overview.valueOrNull;
    final tabPetId = _tabPetId(ref, data);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: overview.when(
          data: (value) => RefreshIndicator(
            onRefresh: () => ref.refresh(familyOverviewProvider.future),
            child: _FamilySpace(overview: value),
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => ErrorRetryView(
            message: error is ApiException
                ? error.userMessage
                : '加载家庭信息失败，请稍后重试',
            onRetry: () => ref.invalidate(familyOverviewProvider),
          ),
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        current: AppTab.family,
        petId: tabPetId,
      ),
    );
  }

  int? _tabPetId(WidgetRef ref, FamilyOverview? data) {
    if (data == null || data.pets.isEmpty) return null;
    final current = ref.watch(currentPetIdProvider);
    final match = data.pets.where((pet) => pet.id == current);
    return match.isEmpty ? data.pets.first.id : match.first.id;
  }
}

class _FamilySpace extends ConsumerWidget {
  const _FamilySpace({required this.overview});

  final FamilyOverview overview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final invite = ref.watch(lastInviteCodeProvider);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(
        top: AppSpacing.lg,
        bottom: AppSpacing.xl,
      ),
      children: <Widget>[
        _Header(overview: overview),
        _PrivacyCard(overview: overview, inviteCode: invite?.inviteCode),
        _MembersCard(overview: overview),
        _PetsCard(overview: overview),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.overview});

  final FamilyOverview overview;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.sm,
        AppSpacing.md,
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              overview.current.family.name,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          TextButton.icon(
            onPressed: () => showInviteSheet(context, overview),
            icon: const Icon(Icons.link_rounded, size: 18),
            label: const Text('邀请码'),
          ),
          IconButton(
            tooltip: '家庭设置',
            onPressed: () => showFamilySettingsSheet(context, overview),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
    );
  }
}

class _PrivacyCard extends StatelessWidget {
  const _PrivacyCard({required this.overview, this.inviteCode});

  final FamilyOverview overview;
  final String? inviteCode;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.lock_outline_rounded,
                size: 16,
                color: AppColors.primary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                '仅家庭成员可见',
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              RoleChip(role: overview.current.myRole),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${overview.pets.length} 只宠物  ·  '
            '${overview.current.members.length} 位成员  ·  私密',
            style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
          ),
          const Divider(height: AppSpacing.xl),
          InkWell(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            onTap: () => showInviteSheet(context, overview),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Row(
                children: <Widget>[
                  const Icon(
                    Icons.vpn_key_outlined,
                    size: 18,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text('邀请码', style: textTheme.bodyMedium),
                  const Spacer(),
                  if (inviteCode != null)
                    Text(
                      inviteCode!,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2,
                        color: AppColors.primary,
                      ),
                    )
                  else
                    Text(
                      '生成邀请码',
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  const SizedBox(width: AppSpacing.xs),
                  Icon(
                    inviteCode != null
                        ? Icons.copy_rounded
                        : Icons.chevron_right,
                    size: 18,
                    color: AppColors.primary,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MembersCard extends ConsumerWidget {
  const _MembersCard({required this.overview});

  final FamilyOverview overview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final members = overview.current.members;
    return SectionCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.xs,
            ),
            child: Row(
              children: <Widget>[
                Text(
                  '家庭成员',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  '${members.length} 位',
                  style: textTheme.bodySmall
                      ?.copyWith(color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          for (var i = 0; i < members.length; i++) ...<Widget>[
            if (i > 0) const Divider(height: 1, indent: 68),
            _MemberRow(overview: overview, member: members[i]),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Text(
              '点成员行可移除或转让管理员；退出与解散在家庭设置中。家庭始终保留一名管理员。',
              style: textTheme.bodySmall?.copyWith(
                color: AppColors.textMuted,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({required this.overview, required this.member});

  final FamilyOverview overview;
  final Member member;

  @override
  Widget build(BuildContext context) {
    final canManage = overview.isAdmin && !member.isMe;
    return InkWell(
      onTap: canManage
          ? () => showMemberActionSheet(context, overview, member)
          : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: <Widget>[
            MemberAvatar(member: member),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    member.displayName + (member.isMe ? '（我）' : ''),
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    member.account,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
            RoleChip(role: member.role),
            if (canManage) ...<Widget>[
              const SizedBox(width: AppSpacing.xs),
              const Icon(
                Icons.chevron_right,
                size: 18,
                color: AppColors.textMuted,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PetsCard extends ConsumerWidget {
  const _PetsCard({required this.overview});

  final FamilyOverview overview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final pets = overview.pets;
    return SectionCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.sm,
              AppSpacing.xs,
            ),
            child: Row(
              children: <Widget>[
                Text(
                  '本家庭宠物',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => context.push('/pets/new'),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('新增'),
                ),
              ],
            ),
          ),
          if (pets.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: Text(
                '还没有宠物档案，先添加一只吧。',
                style: textTheme.bodyMedium
                    ?.copyWith(color: AppColors.textMuted),
              ),
            )
          else
            for (var i = 0; i < pets.length; i++) ...<Widget>[
              if (i > 0) const Divider(height: 1, indent: 84),
              _PetRow(pet: pets[i]),
            ],
          const SizedBox(height: AppSpacing.sm),
        ],
      ),
    );
  }
}

class _PetRow extends ConsumerWidget {
  const _PetRow({required this.pet});

  final Pet pet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      onTap: () {
        ref.read(currentPetIdProvider.notifier).state = pet.id;
        context.push('/pets/${pet.id}');
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: <Widget>[
            _PetThumb(pet: pet),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Flexible(
                        child: Text(
                          pet.name,
                          style: textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w600),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      RecognizeBadge(recognizable: pet.recognizable),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    petSubtitle(pet),
                    style: textTheme.bodySmall
                        ?.copyWith(color: AppColors.textMuted),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              size: 20,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}

class _PetThumb extends StatelessWidget {
  const _PetThumb({required this.pet});

  final Pet pet;

  @override
  Widget build(BuildContext context) {
    final asset = 'assets/mock/photo_${pet.id % 3 + 1}.png';
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Image.asset(
        asset,
        width: 56,
        height: 56,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          width: 56,
          height: 56,
          color: AppColors.primarySoft,
          child: const Icon(
            Icons.pets_rounded,
            size: 24,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}

void _petGoneToastAndPop(BuildContext context) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('宠物不存在或已删除')),
  );
  if (context.canPop()) context.pop();
}

class _PetErrorBody extends StatelessWidget {
  const _PetErrorBody({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final apiError = error is ApiException ? error as ApiException : null;
    if (apiError?.code == ErrorCode.petNotFound) {
      return const Center(child: Text('宠物不存在或已删除'));
    }
    return ErrorRetryView(
      message: apiError?.userMessage ?? '加载宠物档案失败，请稍后重试',
      onRetry: onRetry,
    );
  }
}

/// FIG.12 宠物档案。
class PetDetailPage extends ConsumerStatefulWidget {
  const PetDetailPage({super.key});

  @override
  ConsumerState<PetDetailPage> createState() => _PetDetailPageState();
}

class _PetDetailPageState extends ConsumerState<PetDetailPage> {
  bool _goneNotified = false;

  @override
  Widget build(BuildContext context) {
    final petId =
        int.tryParse(GoRouterState.of(context).pathParameters['petId'] ?? '');
    if (petId == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('宠物不存在或已删除')),
      );
    }
    final detail = ref.watch(petDetailProvider(petId));
    final overview = ref.watch(familyOverviewProvider).valueOrNull;

    ref.listen<AsyncValue<Pet>>(petDetailProvider(petId), (previous, next) {
      final error = next.error;
      if (error is ApiException &&
          error.code == ErrorCode.petNotFound &&
          !_goneNotified) {
        _goneNotified = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _petGoneToastAndPop(context);
        });
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(detail.valueOrNull?.name ?? '宠物档案'),
        actions: <Widget>[
          IconButton(
            tooltip: '切换宠物',
            onPressed: () => context.push('/pets/switch'),
            icon: const Icon(Icons.swap_horiz_rounded),
          ),
          if (overview != null)
            TextButton(
              onPressed: () => context.push(
                overview.isAdmin
                    ? '/pets/$petId/edit'
                    : '/pets/$petId/readonly',
              ),
              child: const Text('编辑'),
            ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: detail.when(
        data: (pet) => _PetDetailBody(pet: pet, petId: petId),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _PetErrorBody(
          error: error,
          onRetry: () => ref.invalidate(petDetailProvider(petId)),
        ),
      ),
    );
  }
}

class _PetDetailBody extends ConsumerWidget {
  const _PetDetailBody({required this.pet, required this.petId});

  final Pet pet;
  final int petId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photos = ref.watch(recentPhotosProvider(petId));
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(petDetailProvider(petId));
        ref.invalidate(recentPhotosProvider(petId));
        await ref.read(petDetailProvider(petId).future);
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(
          top: AppSpacing.md,
          bottom: AppSpacing.xl,
        ),
        children: <Widget>[
          PetHero(pet: pet),
          PetSegments(
            pet: pet,
            albumTotal: photos.valueOrNull?.total,
            onAlbumTap: () => context.push('/pets/$petId/photos'),
            onDiaryTap: () => context.push('/pets/$petId/diaries'),
            onSamplesTap: () => context.push('/pets/$petId/samples'),
          ),
          PetDetailCard(pet: pet),
          RecentPhotosSection(
            photos: photos,
            onRetry: () => ref.invalidate(recentPhotosProvider(petId)),
            onTap: (photo) => context.push('/photos/${photo.id}'),
          ),
        ],
      ),
    );
  }
}

/// FIG.13 新增宠物。
class PetCreatePage extends ConsumerStatefulWidget {
  const PetCreatePage({super.key});

  @override
  ConsumerState<PetCreatePage> createState() => _PetCreatePageState();
}

class _PetCreatePageState extends ConsumerState<PetCreatePage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _customTypeController = TextEditingController();
  final TextEditingController _breedController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  String _typeChoice = kPetTypeOptions.first;
  DateTime? _birthDate;
  bool _busy = false;
  String? _error;

  String get _resolvedType => _typeChoice == kCustomType
      ? _customTypeController.text.trim()
      : _typeChoice;

  @override
  void dispose() {
    _nameController.dispose();
    _customTypeController.dispose();
    _breedController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 1, now.month, now.day),
      firstDate: DateTime(1990),
      lastDate: now,
      helpText: '选择出生日期',
      cancelText: '取消',
      confirmText: '确定',
    );
    if (picked != null && mounted) {
      setState(() => _birthDate = picked);
    }
  }

  Future<void> _save() async {
    if (_busy) return;
    final name = _nameController.text.trim();
    final type = _resolvedType;
    final breed = _breedController.text.trim();
    final note = _noteController.text.trim();
    final invalid = validatePetForm(
      name: name,
      type: type,
      breed: breed,
      note: note,
    );
    if (invalid != null) {
      setState(() => _error = invalid);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    final result = await ref.read(petRepositoryProvider).create(
          name: name,
          type: type,
          breed: breed.isEmpty ? null : breed,
          birthDate: _birthDate,
          note: note.isEmpty ? null : note,
        );
    if (!mounted) return;
    setState(() => _busy = false);
    final error = result.error;
    if (error != null) {
      setState(() => _error = error.userMessage);
      return;
    }
    final pet = result.requireData();
    ref.invalidate(familyOverviewProvider);
    ref.read(currentPetIdProvider.notifier).state = pet.id;
    messenger.showSnackBar(const SnackBar(content: Text('档案已创建')));
    context.go('/pets');
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('添加宠物')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
        children: <Widget>[
          Row(
            children: <Widget>[
              CircleAvatar(
                radius: 32,
                backgroundColor: AppColors.divider,
                child: const Icon(
                  Icons.image_outlined,
                  size: 28,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '头像可稍后补，不影响建档。',
                      style: textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '照片统一在相册里管理，建档时不强制上传。',
                      style: textTheme.bodySmall
                          ?.copyWith(color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          PetFormFields(
            nameController: _nameController,
            customTypeController: _customTypeController,
            breedController: _breedController,
            noteController: _noteController,
            typeChoice: _typeChoice,
            onTypeChanged: (value) {
              if (value == null) return;
              setState(() => _typeChoice = value);
            },
            birthDate: _birthDate,
            onPickBirthDate: _pickBirthDate,
            onClearBirthDate: () => setState(() => _birthDate = null),
          ),
          const SizedBox(height: AppSpacing.lg),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Text(
              '档案按宠物标识区分，允许同名；第一版不提供档案删除。',
              style: textTheme.bodySmall?.copyWith(
                color: AppColors.text,
                height: 1.5,
              ),
            ),
          ),
          if (_error != null) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            Text(
              _error!,
              style: textTheme.bodySmall?.copyWith(color: AppColors.danger),
            ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              FilledButton(
                key: const Key('pet-save-button'),
                onPressed: _busy ? null : _save,
                child: _busy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.onPrimary,
                        ),
                      )
                    : const Text('保存档案'),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                '保存后会回到家庭宠物列表，可继续登记识别样本。',
                style: textTheme.bodySmall
                    ?.copyWith(color: AppColors.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// FIG.14 编辑宠物（仅管理员）。
class PetEditPage extends ConsumerStatefulWidget {
  const PetEditPage({super.key});

  @override
  ConsumerState<PetEditPage> createState() => _PetEditPageState();
}

class _PetEditPageState extends ConsumerState<PetEditPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _customTypeController = TextEditingController();
  final TextEditingController _breedController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  String _typeChoice = kPetTypeOptions.first;
  DateTime? _birthDate;
  bool _initialized = false;
  bool _redirected = false;
  bool _goneNotified = false;
  bool _busy = false;
  String? _error;

  String get _resolvedType => _typeChoice == kCustomType
      ? _customTypeController.text.trim()
      : _typeChoice;

  @override
  void dispose() {
    _nameController.dispose();
    _customTypeController.dispose();
    _breedController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _prefill(Pet pet) {
    _initialized = true;
    _nameController.text = pet.name;
    if (kPetTypeOptions.contains(pet.type) && pet.type != kCustomType) {
      _typeChoice = pet.type;
    } else {
      _typeChoice = kCustomType;
      _customTypeController.text = pet.type;
    }
    _breedController.text = pet.breed ?? '';
    _noteController.text = pet.note ?? '';
    _birthDate = pet.birthDate;
  }

  Map<String, dynamic> _changes(Pet original) {
    final changes = <String, dynamic>{};
    final name = _nameController.text.trim();
    if (name != original.name) changes['name'] = name;
    final type = _resolvedType;
    if (type != original.type) changes['type'] = type;
    final breed = _breedController.text.trim();
    if (breed != (original.breed ?? '')) {
      changes['breed'] = breed.isEmpty ? null : breed;
    }
    final note = _noteController.text.trim();
    if (note != (original.note ?? '')) {
      changes['note'] = note.isEmpty ? null : note;
    }
    final birth = _birthDate;
    final originalBirth = original.birthDate;
    bool birthChanged;
    if (birth == null && originalBirth == null) {
      birthChanged = false;
    } else if (birth == null || originalBirth == null) {
      birthChanged = true;
    } else {
      birthChanged = birth.year != originalBirth.year ||
          birth.month != originalBirth.month ||
          birth.day != originalBirth.day;
    }
    if (birthChanged) {
      changes['birthDate'] = birth == null ? null : formatDate(birth);
    }
    return changes;
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 1, now.month, now.day),
      firstDate: DateTime(1990),
      lastDate: now,
      helpText: '选择出生日期',
      cancelText: '取消',
      confirmText: '确定',
    );
    if (picked != null && mounted) {
      setState(() => _birthDate = picked);
    }
  }

  Future<void> _save(Pet pet) async {
    if (_busy) return;
    final name = _nameController.text.trim();
    final type = _resolvedType;
    final breed = _breedController.text.trim();
    final note = _noteController.text.trim();
    final invalid = validatePetForm(
      name: name,
      type: type,
      breed: breed,
      note: note,
    );
    if (invalid != null) {
      setState(() => _error = invalid);
      return;
    }
    final changes = _changes(pet);
    final messenger = ScaffoldMessenger.of(context);
    if (changes.isEmpty) {
      messenger.showSnackBar(const SnackBar(content: Text('没有修改')));
      context.pop();
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final result =
        await ref.read(petRepositoryProvider).update(pet.id, changes);
    if (!mounted) return;
    setState(() => _busy = false);
    final error = result.error;
    if (error != null) {
      if (error.code == ErrorCode.forbidden) {
        messenger.showSnackBar(const SnackBar(content: Text('仅管理员可编辑')));
      } else {
        setState(() => _error = error.userMessage);
      }
      return;
    }
    ref.invalidate(petDetailProvider(pet.id));
    ref.invalidate(familyOverviewProvider);
    messenger.showSnackBar(const SnackBar(content: Text('档案已保存')));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final petId =
        int.tryParse(GoRouterState.of(context).pathParameters['petId'] ?? '');
    if (petId == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('宠物不存在或已删除')),
      );
    }
    final role = ref.watch(familyOverviewProvider).valueOrNull?.current.myRole;
    if (role != null && role != 'ADMIN' && !_redirected) {
      _redirected = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.pushReplacement('/pets/$petId/readonly');
      });
    }
    final detail = ref.watch(petDetailProvider(petId));
    ref.listen<AsyncValue<Pet>>(petDetailProvider(petId), (previous, next) {
      final error = next.error;
      if (error is ApiException &&
          error.code == ErrorCode.petNotFound &&
          !_goneNotified) {
        _goneNotified = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _petGoneToastAndPop(context);
        });
      }
    });

    return Scaffold(
      appBar: AppBar(
        leading: TextButton(
          onPressed: () => context.pop(),
          child: const Text('取消'),
        ),
        leadingWidth: 64,
        title: const Text('编辑档案'),
        actions: <Widget>[
          TextButton(
            key: const Key('pet-save-button'),
            onPressed: _busy || detail.valueOrNull == null
                ? null
                : () => _save(detail.requireValue),
            child: const Text('保存'),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: role != null && role != 'ADMIN'
          ? const Center(child: CircularProgressIndicator())
          : detail.when(
              data: (pet) {
                if (!_initialized) _prefill(pet);
                return _buildForm(pet);
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => _PetErrorBody(
                error: error,
                onRetry: () => ref.invalidate(petDetailProvider(petId)),
              ),
            ),
    );
  }

  Widget _buildForm(Pet pet) {
    final textTheme = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      children: <Widget>[
        Row(
          children: <Widget>[
            ClipOval(
              child: SizedBox(
                width: 64,
                height: 64,
                child: PhotoImage(
                  path: 'assets/mock/photo_${pet.id % 3 + 1}.png',
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                '第一版不提供头像上传；修改名称、类型不影响照片与日记归属。',
                style: textTheme.bodySmall
                    ?.copyWith(color: AppColors.textMuted),
              ),
            ),
            TextButton(
              onPressed: null,
              child: const Text('更换'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        PetFormFields(
          nameController: _nameController,
          customTypeController: _customTypeController,
          breedController: _breedController,
          noteController: _noteController,
          typeChoice: _typeChoice,
          onTypeChanged: (value) {
            if (value == null) return;
            setState(() => _typeChoice = value);
          },
          birthDate: _birthDate,
          onPickBirthDate: _pickBirthDate,
          onClearBirthDate: () => setState(() => _birthDate = null),
        ),
        const SizedBox(height: AppSpacing.lg),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Text(
            '编辑权限仅管理员；普通成员打开这一页为只读。',
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.text,
              height: 1.5,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Text(
          '不可改',
          style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
        ),
        const SizedBox(height: AppSpacing.sm),
        SectionCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.md,
                ),
                child: Row(
                  children: <Widget>[
                    Text('宠物标识', style: textTheme.bodyLarge),
                    const Spacer(),
                    Text(
                      petCode(pet.id),
                      style: textTheme.bodyMedium
                          ?.copyWith(color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, indent: AppSpacing.lg),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.md,
                ),
                child: Row(
                  children: <Widget>[
                    Text('删除档案', style: textTheme.bodyLarge),
                    const Spacer(),
                    Text(
                      '第一版不提供',
                      style: textTheme.bodyMedium
                          ?.copyWith(color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '改名不改归属：相册与日记按宠物标识关联，不靠名字匹配。',
          style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
        ),
        if (_error != null) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          Text(
            _error!,
            style: textTheme.bodySmall?.copyWith(color: AppColors.danger),
          ),
        ],
      ],
    );
  }
}

/// FIG.15 档案只读（普通成员）。
class PetReadonlyPage extends ConsumerStatefulWidget {
  const PetReadonlyPage({super.key});

  @override
  ConsumerState<PetReadonlyPage> createState() => _PetReadonlyPageState();
}

class _PetReadonlyPageState extends ConsumerState<PetReadonlyPage> {
  bool _goneNotified = false;

  @override
  Widget build(BuildContext context) {
    final petId =
        int.tryParse(GoRouterState.of(context).pathParameters['petId'] ?? '');
    if (petId == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('宠物不存在或已删除')),
      );
    }
    final detail = ref.watch(petDetailProvider(petId));
    ref.listen<AsyncValue<Pet>>(petDetailProvider(petId), (previous, next) {
      final error = next.error;
      if (error is ApiException &&
          error.code == ErrorCode.petNotFound &&
          !_goneNotified) {
        _goneNotified = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _petGoneToastAndPop(context);
        });
      }
    });

    final pet = detail.valueOrNull;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: <Widget>[
            Flexible(
              child: Text(
                pet?.name ?? '宠物档案',
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            const Text(
              '只读',
              style: TextStyle(
                fontSize: AppFontSize.body,
                fontWeight: FontWeight.w400,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
      body: detail.when(
        data: (value) => _PetReadonlyBody(pet: value),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _PetErrorBody(
          error: error,
          onRetry: () => ref.invalidate(petDetailProvider(petId)),
        ),
      ),
      bottomNavigationBar: pet == null
          ? null
          : SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.lg,
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            context.push('/pets/${pet.id}/photos'),
                        icon: const Icon(Icons.photo_library_outlined, size: 18),
                        label: const Text('相册'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () =>
                            context.push('/pets/${pet.id}/diaries'),
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('写日记'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _PetReadonlyBody extends ConsumerWidget {
  const _PetReadonlyBody({required this.pet});

  final Pet pet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photos = ref.watch(recentPhotosProvider(pet.id));
    return ListView(
      padding: const EdgeInsets.only(
        top: AppSpacing.md,
        bottom: AppSpacing.xl,
      ),
      children: <Widget>[
        PetHero(pet: pet, readonly: true),
        const SizedBox(height: AppSpacing.lg),
        _CapabilityCard(petId: pet.id),
        const SizedBox(height: AppSpacing.md),
        RecentPhotosSection(
          photos: photos,
          onRetry: () => ref.invalidate(recentPhotosProvider(pet.id)),
          onTap: (photo) => context.push('/photos/${photo.id}'),
        ),
      ],
    );
  }
}

class _CapabilityCard extends StatelessWidget {
  const _CapabilityCard({required this.petId});

  final int petId;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SectionCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _CapabilityRow(
                label: '编辑档案',
                trailing: Text(
                  '仅管理员',
                  style: textTheme.bodyMedium
                      ?.copyWith(color: AppColors.textMuted),
                ),
              ),
              const Divider(height: 1, indent: AppSpacing.lg),
              _CapabilityRow(
                label: '识别样本',
                onTap: () => context.push('/pets/$petId/samples'),
                trailing: Text(
                  '可登记',
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Divider(height: 1, indent: AppSpacing.lg),
              _CapabilityRow(
                label: '加照片 / 日记',
                onTap: () => context.push('/pets/$petId/photos'),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: const Text(
                    '可以',
                    style: TextStyle(
                      fontSize: AppFontSize.caption,
                      color: AppColors.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Text(
            '全部内容都能看，也能继续添加照片与日记；宠物档案仅管理员可编辑，识别样本任何成员都可登记。',
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.textMuted,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}

class _CapabilityRow extends StatelessWidget {
  const _CapabilityRow({
    required this.label,
    required this.trailing,
    this.onTap,
  });

  final String label;
  final Widget trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: <Widget>[
          Text(label, style: Theme.of(context).textTheme.bodyLarge),
          const Spacer(),
          trailing,
          if (onTap != null) ...<Widget>[
            const SizedBox(width: AppSpacing.xs),
            const Icon(
              Icons.chevron_right,
              size: 18,
              color: AppColors.textMuted,
            ),
          ],
        ],
      ),
    );
    if (onTap == null) return row;
    return InkWell(onTap: onTap, child: row);
  }
}

/// FIG.16 宠物切换。
class PetSwitchPage extends ConsumerWidget {
  const PetSwitchPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overview = ref.watch(familyOverviewProvider);
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: <Widget>[
            const Text('切到哪只？'),
            const SizedBox(width: AppSpacing.sm),
            if (overview.valueOrNull != null)
              Text(
                '家庭 ${overview.valueOrNull!.pets.length} 只',
                style: const TextStyle(
                  fontSize: AppFontSize.body,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textMuted,
                ),
              ),
          ],
        ),
      ),
      body: overview.when(
        data: (value) => _SwitchBody(overview: value),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ErrorRetryView(
          message: error is ApiException
              ? error.userMessage
              : '加载宠物列表失败，请稍后重试',
          onRetry: () => ref.invalidate(familyOverviewProvider),
        ),
      ),
    );
  }
}

class _SwitchBody extends ConsumerWidget {
  const _SwitchBody({required this.overview});

  final FamilyOverview overview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final pets = overview.pets;
    if (pets.isEmpty) {
      return Center(
        child: Text(
          '还没有宠物档案，先去新增一只吧。',
          style: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
        ),
      );
    }
    final currentId = ref.watch(currentPetIdProvider);
    final matched = pets.where((pet) => pet.id == currentId);
    final currentPet = matched.isEmpty ? pets.first : matched.first;
    final candidates = pets.where((pet) => pet.recognizable).toList();

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          child: Text(
            '切换只改变当前浏览的宠物，不改变任何照片的归属。',
            style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
          ),
        ),
        SectionCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: <Widget>[
              for (var i = 0; i < pets.length; i++) ...<Widget>[
                if (i > 0) const Divider(height: 1, indent: 84),
                _SwitchRow(
                  pet: pets[i],
                  selected: pets[i].id == currentPet.id,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _CandidateCard(
          pets: pets,
          candidates: candidates,
          currentPetId: currentPet.id,
        ),
      ],
    );
  }
}

class _SwitchRow extends ConsumerWidget {
  const _SwitchRow({required this.pet, required this.selected});

  final Pet pet;
  final bool selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      onTap: () {
        ref.read(currentPetIdProvider.notifier).state = pet.id;
        context.pop();
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: <Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: SizedBox(
                width: 56,
                height: 56,
                child: PhotoImage(
                  path: 'assets/mock/photo_${pet.id % 3 + 1}.png',
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Flexible(
                        child: Text(
                          pet.name,
                          style: textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w600),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      if (selected)
                        const _CurrentChip()
                      else if (!pet.recognizable)
                        const RecognizeBadge(recognizable: false),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '样本 ${pet.sampleCount}',
                    style: textTheme.bodySmall
                        ?.copyWith(color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
            Icon(
              selected ? Icons.check_rounded : Icons.chevron_right,
              size: 20,
              color: selected ? AppColors.success : AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}

class _CurrentChip extends StatelessWidget {
  const _CurrentChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: const Text(
        '当前',
        style: TextStyle(
          fontSize: AppFontSize.caption,
          color: AppColors.success,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _CandidateCard extends StatelessWidget {
  const _CandidateCard({
    required this.pets,
    required this.candidates,
    required this.currentPetId,
  });

  final List<Pet> pets;
  final List<Pet> candidates;
  final int currentPetId;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                '端侧识别',
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: candidates.isEmpty
                      ? AppColors.divider
                      : AppColors.success.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Text(
                  candidates.isEmpty
                      ? '暂无可识别宠物'
                      : '已启用 · ${candidates.length} 只',
                  style: TextStyle(
                    fontSize: AppFontSize.caption,
                    fontWeight: FontWeight.w600,
                    color: candidates.isEmpty
                        ? AppColors.textMuted
                        : AppColors.success,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: <Widget>[
              for (final pet in pets)
                _CandidateChip(
                  pet: pet,
                  active: pet.recognizable,
                  current: pet.id == currentPetId,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            '第一版仅用已登记宠物作为候选；其他宠物仍可手动归档。',
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.textMuted,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _CandidateChip extends StatelessWidget {
  const _CandidateChip({
    required this.pet,
    required this.active,
    required this.current,
  });

  final Pet pet;
  final bool active;
  final bool current;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: active
            ? AppColors.success.withValues(alpha: 0.12)
            : AppColors.divider,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: current && active
            ? Border.all(color: AppColors.success.withValues(alpha: 0.5))
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          ClipOval(
            child: SizedBox(
              width: 22,
              height: 22,
              child: PhotoImage(
                path: 'assets/mock/photo_${pet.id % 3 + 1}.png',
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            pet.name,
            style: TextStyle(
              fontSize: AppFontSize.body,
              fontWeight: FontWeight.w500,
              color: active ? AppColors.success : AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
