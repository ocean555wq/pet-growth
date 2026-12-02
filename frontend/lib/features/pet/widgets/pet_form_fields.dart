import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../family/family_data.dart';

/// 常用宠物类型；选择「其他」时展示自定义输入。
const List<String> kPetTypeOptions = <String>['猫', '狗', '鸟', '兔', '其他'];

const String kCustomType = '其他';

/// 契约 §4.2 / §4.4 的字段校验，返回第一条错误文案。
String? validatePetForm({
  required String name,
  required String type,
  required String breed,
  required String note,
}) {
  if (name.isEmpty) return '请填写宠物名称';
  if (name.length > 32) return '名称最多 32 字';
  if (type.isEmpty) return '请填写类型';
  if (type.length > 32) return '类型最多 32 字';
  if (breed.length > 64) return '品种最多 64 字';
  if (note.length > 500) return '备注最多 500 字';
  return null;
}

/// FIG.13 / FIG.14 共用表单字段（不含底部按钮与头像区）。
class PetFormFields extends StatelessWidget {
  const PetFormFields({
    super.key,
    required this.nameController,
    required this.customTypeController,
    required this.breedController,
    required this.noteController,
    required this.typeChoice,
    required this.onTypeChanged,
    required this.birthDate,
    required this.onPickBirthDate,
    required this.onClearBirthDate,
  });

  final TextEditingController nameController;
  final TextEditingController customTypeController;
  final TextEditingController breedController;
  final TextEditingController noteController;
  final String typeChoice;
  final ValueChanged<String?> onTypeChanged;
  final DateTime? birthDate;
  final VoidCallback onPickBirthDate;
  final VoidCallback onClearBirthDate;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        TextField(
          key: const Key('pet-name-field'),
          controller: nameController,
          maxLength: 32,
          decoration: const InputDecoration(
            labelText: '名称 · 必填',
            hintText: '例如：橘子',
            counterText: '',
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        DropdownButtonFormField<String>(
          key: const Key('pet-type-field'),
          initialValue: typeChoice,
          decoration: const InputDecoration(labelText: '类型 · 必填'),
          items: <DropdownMenuItem<String>>[
            for (final option in kPetTypeOptions)
              DropdownMenuItem<String>(value: option, child: Text(option)),
          ],
          onChanged: onTypeChanged,
        ),
        if (typeChoice == kCustomType) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          TextField(
            key: const Key('pet-custom-type-field'),
            controller: customTypeController,
            maxLength: 32,
            decoration: const InputDecoration(
              labelText: '自定义类型',
              hintText: '例如：龙猫',
              counterText: '',
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        TextField(
          key: const Key('pet-breed-field'),
          controller: breedController,
          maxLength: 64,
          decoration: const InputDecoration(
            labelText: '品种 · 选填',
            hintText: '例如：橘猫 / 中华田园猫',
            counterText: '',
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _BirthField(
          birthDate: birthDate,
          onPick: onPickBirthDate,
          onClear: onClearBirthDate,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '出生日期可未知；不填不影响成长时间轴按拍摄日期排序。',
          style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          key: const Key('pet-note-field'),
          controller: noteController,
          maxLength: 500,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: '备注 · 选填',
            hintText: '例如：捡来的小橘，右后脚有一点白。',
            counterText: '',
            alignLabelWithHint: true,
          ),
        ),
      ],
    );
  }
}

class _BirthField extends StatelessWidget {
  const _BirthField({
    required this.birthDate,
    required this.onPick,
    required this.onClear,
  });

  final DateTime? birthDate;
  final VoidCallback onPick;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hasValue = birthDate != null;
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        key: const Key('pet-birth-field'),
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onPick,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          child: Row(
            children: <Widget>[
              Text('出生日期 · 选填', style: textTheme.bodyLarge),
              const Spacer(),
              Text(
                hasValue ? formatDay(birthDate!) : '未填写',
                style: textTheme.bodyMedium?.copyWith(
                  color: hasValue ? AppColors.text : AppColors.textMuted,
                ),
              ),
              if (hasValue)
                IconButton(
                  tooltip: '清除出生日期',
                  visualDensity: VisualDensity.compact,
                  onPressed: onClear,
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: AppColors.textMuted,
                  ),
                )
              else
                const Padding(
                  padding: EdgeInsets.only(left: AppSpacing.xs),
                  child: Icon(
                    Icons.calendar_today_outlined,
                    size: 18,
                    color: AppColors.textMuted,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
