# D 步批次二报告：宠物档案（FIG.12–16）

日期：2026-12-02
范围：正式页面实现第二批，仅 FIG.12–16 宠物档案；FIG.17–22 与 FIG.23+ 保持占位。
约束：仅 Android / debug；全部接口走 Mock；不改 `docs/api-contract.md`（V1.3 冻结）；不改路由表（复用既有 32 条）；不加依赖；`Pet.avatarUrl` 恒为 null。

## 1. 完成内容

| 设计 | 实现 | 说明 |
| --- | --- | --- |
| FIG.12 宠物档案 | `PetDetailPage` + `petDetailProvider` / `recentPhotosProvider` | 从 `pathParameters['petId']` 取 id；标题为宠物名，右侧「切换宠物」+「编辑」（管理员→`/edit`，成员→`/readonly`）。头图 + 展示用 `PET-xxx` + 名称/类型/品种标签 + `RecognizeBadge`；分段条：相册=timeline `total`、日记不显示数量、识别样本=`sampleCount`；详情卡（类型/出生+本地「约 X 岁 Y 个月」/品种/备注）；「最近的照片」3 列网格取 timeline 第一页 6 张，空态/失败态局部展示；30001 统一 toast「宠物不存在或已删除」并返回。 |
| FIG.13 新增宠物 | `PetCreatePage` + `PetFormFields` | 名称必填 1–32；类型下拉（猫/狗/鸟/兔/其他 + 其他自定义输入）；品种 ≤64；出生日期选填（日期选择 + 清除）；备注 ≤500；头像占位说明「头像可稍后补」；「档案按宠物标识区分，允许同名；第一版不提供档案删除」。保存防重复 + loading；成功后 `invalidate(familyOverviewProvider)`、当前宠物切为新 id、回 `/pets` 并提示「档案已创建」。契约 §4.2：任何角色（含成员）可创建。 |
| FIG.14 编辑宠物（管理员） | `PetEditPage` | 非管理员进入即被 `pushReplacement` 到 `/readonly`（路由守卫），PATCH 再由接口 40300 兜底（双重保险）。进页用 `petDetailProvider` 预填；保存仅 PATCH 变更字段（含清空为 null、出生日期按年月日比较），无变更直接提示「没有修改」返回。头像「更换」禁用并注明「第一版不提供头像上传」；不可改区展示 `PET-xxx` 与「删除档案 第一版不提供」。40300 → toast「仅管理员可编辑」。 |
| FIG.15 档案只读（成员） | `PetReadonlyPage` | 复用档案头图与最近照片；标题追加「只读」、标签「普通成员」、隐藏编辑入口。能力卡：编辑档案=仅管理员、识别样本=可登记（→ `/samples` 占位）、加照片/日记=可以（→ `/photos` 占位）；底部「相册」「写日记」按钮。 |
| FIG.16 切换宠物 | `PetSwitchPage` | 家庭宠物来自 `familyOverviewProvider`，当前项取 `currentPetIdProvider`（空则第一只），显示「当前」+ 对勾；未识别宠物显示「仅手动归档」+「样本 N」；不展示相册/日记数量。点选只写 `currentPetIdProvider` 并返回，附注「只改变当前浏览的宠物，不改变照片归属」。识别候选：`recognizable` 为绿色候选、其余灰色，说明「第一版仅用已登记宠物作为候选」。 |
| 共享 | `pet_data.dart`（`petDetailProvider`、`recentPhotosProvider`、`petCode`、`petAgeLabel`）、`PetHero`/`PetSegments`/`PetDetailCard`/`RecentPhotosSection`/`PhotoImage`、`PetFormFields`/`validatePetForm` | 复用 `AppColors/AppSpacing/AppRadius` 与 `SectionCard、RecognizeBadge、InfoRow、ErrorRetryView、RoleChip、AppBottomNav`；无新增依赖、无 URL 字面量。 |

## 2. 关键决策

1. **`PET-xxx` 仅展示**：契约无 `petCode` 字段（附录 C-3），`petCode(id)` 由 id 派生（三位补零）只用于头图角标与「宠物标识」行，不提交、不参与任何接口。
2. **角色来源**：`SessionState` 只有 `hasToken/userId/familyId`，无角色。详情/编辑/只读页统一从 `familyOverviewProvider.current.myRole` 取角色；编辑页同时做路由重定向与接口 40300 兜底。
3. **不伪造计数**：契约无相册/日记聚合接口。FIG.12 相册数取 timeline `total`，日记不显示数量；FIG.16 不显示相册/日记数量，仅显示 `sampleCount`。
4. **FIG.15「识别样本」文案**：设计稿为「待确认」，按契约 §5.1（任何成员可登记样本）改为「可登记」；本批样本页仍为占位，不实现登记流程。
5. **头像**：第一版不提供上传，`avatarUrl` 恒为 null；新增页显示占位与说明，编辑页「更换」按钮禁用。
6. **30001 统一处理**：详情/编辑/只读三页监听 `petDetailProvider` 错误，30001 时 toast「宠物不存在或已删除」并返回上一页；错误占位同样显示该文案。
7. **年龄为本地推导**：`petAgeLabel` 由 `birthDate` 与当前日期计算「约 X 岁 Y 个月」，仅展示，不回写、不影响接口。
8. **切换语义**：切换只改变 `currentPetIdProvider`；已打开的档案页仍停留在该只宠物（切换不会替换当前 push 的详情页），与「只改变当前浏览的宠物」一致。

## 3. 验证证据

- `flutter analyze`：0 error / 0 warning / 31 info（全部为 `package:flutter/material.dart` 弃用提示；较批次一 +3，来自新增的两个组件文件与新增测试文件）。
- `flutter test`：49 项全部通过（新增 11 项）。
  - `test/widgets/pet_pages_test.dart`（8 项）：FIG.12 管理员展示与编辑入口、FIG.12 成员→只读、FIG.13 空名称阻断、FIG.13 创建参数与当前宠物切换、FIG.14 预填与仅提交备注、FIG.14 成员直入编辑被重定向、FIG.15 能力卡与入口、FIG.16 当前标记与回写。
  - `test/contract/mock_contract_test.dart`（+3 项）：成员创建宠物 201（契约 §4.2）、成员 PATCH 40300、管理员部分更新只改提交字段 + 未知宠物 404/30001。
- 模拟器 emulator-5554 实机验收（截图 `.acceptance/d/10–18`）：
  - `10-fig12-detail-admin.png` 管理员档案（相册 45 / 识别样本 5 / 出生「2023.05.01 · 约 3 岁 7 个月」/ 最近照片网格）。
  - `11-fig14-edit-admin.png` 编辑页预填（名称/类型/品种/出生、更换禁用、PET-101、删除档案不可用）。
  - `12-fig16-switch.png` 切换页（当前标记、仅手动归档、样本 5/3、候选 1 只）。
  - `13-fig12-detail-switched.png` 切到旺财后返回，已打开档案仍为咪咪（切换不替换当前页）。
  - `14-fig16-current-wangcai.png` 再次打开切换页，「当前」已迁移至旺财（端到端回写验证）。
  - `15-fig13-create.png` 新增页（头像占位、类型下拉、出生选填、说明与按钮）。
  - `16-fig13-created.png` 保存后回列表：3 只宠物、新档案「Mango 仅手动归档」、toast「档案已创建」。
  - `17-fig12-detail-member.png` 成员档案页（编辑入口指向只读）。
  - `18-fig15-readonly-member.png` 成员点编辑进入只读页（只读标题、普通成员标签、能力卡、相册/写日记按钮）。
- 说明：Mock 为内存态，重启 App 后新建的 Mango 不保留（截图 16 后切换账号重启验证所致），非缺陷。

## 4. 遗留 / 下一步

- FIG.17–22（识别样本、相册、日记、照片详情等）与 FIG.23+ 仍为占位页，待后续批次。
- 「识别样本」「加照片 / 日记」入口当前跳转到对应占位路由，实际功能随后续批次接入。
- 30001 的页面 toast 分支由代码与契约测试覆盖（接口 404/30001），未单独在设备上构造该场景走查。
- 已知非阻塞项沿用：识别前端不接模型、C-9 解散后数据保留期待产品确认。

按步骤闸门，批次二完成，等待确认后再进入下一批（FIG.17–22），不以本报告自动开工。
