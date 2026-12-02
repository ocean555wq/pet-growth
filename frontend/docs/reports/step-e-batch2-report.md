# E 步批次二报告：日记（FIG.28–32）

日期：2026-12-02
范围：FIG.28 历史日记列表、FIG.29 新增/编辑日记、FIG.30 日记详情、FIG.31 快速写日记、FIG.32 删除日记确认。FIG.19–22 保持占位，未接识别；`recognize_pages.dart` 与路由表原样保留。
约束：仅 Android / debug；全部接口走 Mock（`USE_MOCK` 默认 true）；不改 `docs/api-contract.md`（V1.3 冻结）；不改路由表（复用既有 32 条，仅给 `/diaries/new` 增加可选 query `id`）；不加依赖；不引 `tflite_flutter`、不接端侧识别；业务代码无 URL 字面量、错误提示统一 `ApiException.userMessage`。

## 1. 完成内容

| 设计 | 实现 | 说明 |
| --- | --- | --- |
| FIG.28 历史日记列表 | `DiaryListPage`（`/pets/:petId/diaries`） | `pathParameters['petId']` 取宠物；`diaryListProvider(petId)` 拉取 `page=1,size=100`；`didChangeDependencies` 回写 `currentPetIdProvider`。AppBar「日记 · 宠物名」，右上「快速写日记」`diary-quick` 与「写日记」`diary-write`；副标题「按创建时间倒序 · 共 N 篇」；卡片 `diary-card-{id}`：日期行 `2026.11.21 · 周六 20:30`、正文预览（折叠空白、最多 3 行），作者（已移出附「（已移出成员）」），`canEdit` 时右侧「可编辑」标记；`RefreshIndicator` 下拉；空态 `diary-empty`；超 100 篇显示提示；`AppBottomNav(current: diary)`。30001 →「宠物不存在或已删除」。 |
| FIG.29 新增 / 编辑日记 | `DiaryCreatePage`（`/diaries/new`，编辑复用 `?id=`） | 无 `id` 走新建，有 `id` 先 `diaryDetailProvider(id)` 预填正文（编辑标题「编辑日记」）。表单：`取消`（`diary-cancel`）；「当前宠物」只读 chip `diary-pet`（新建取 `currentPetId`，缺省回退家庭首个宠物；编辑取日记 `petId`）；正文 `diary-content`（最少 8 行、`maxLength 2000`、非空 trim 校验）；灰底说明卡（创建时间/作者系统自动记录、纯文字照片去相册）；`保存日记`/`保存修改` `diary-save`。**无标题输入、无「存草稿」。** 保存调 `create/update`，成功 invalidate 列表（编辑再 invalidate 详情）并 toast「已保存日记」/「日记已更新」，`canPop ? pop : go('/pets/{petId}/diaries')`；10005/40300 兜底 toast `ApiException.userMessage`。 |
| FIG.30 日记详情 | `DiaryDetailPage`（`/diaries/:diaryId`） | 日期 `2026年11月25日 周三 20:30`；正文全文；若 `updatedAt>createdAt` 显示「最后更新 …」；作者行：头像首字、姓名（已移出附注）、`RoleChip` 角色、本人显示「本人记录」绿标、「创建于 …」；AppBar「编辑」`diary-edit-top`，正文操作区「编辑」`diary-edit`/「删除」`diary-delete`（仅 `canEdit`），无权限显示「仅创建者或管理员可编辑、删除这篇日记。」；「去看相册」`diary-goto-album` → `/pets/{petId}/photos`。**无「同一天 N 张照片」统计块。** 50004 `ref.listen` → toast「日记不存在或已删除」并退回。 |
| FIG.31 快速写日记 | `DiaryQuickPage`（`/diaries/quick`） | 既有路由，按弹层形态渲染：半透明遮罩 + 底部圆角卡片 + `SheetHandle`；标题「今天记点什么？」+「给{宠物} · 保存后自动记下时间与作者，普通成员只能改自己的日记。」；正文 `quick-content`（最少 4 行、`maxLength 2000`）；说明「不提供照片附件与事件分类；照片统一在成长相册管理。」；`取消` `quick-cancel` / `保存` `quick-save`。**无标题。** 保存 `create` → invalidate 列表、toast「已保存日记」、退回或回列表。 |
| FIG.32 删除日记确认 | `DiaryDeletePage`（`/diaries/:diaryId/delete`） | 遮罩 + 居中白卡：「删除这篇日记？」+「删除后无法恢复。相册里同一天的照片不受影响。」+ 正文预览；`保留` `diary-keep` / 危险按钮 `删除` `diary-confirm-delete`；无权限 →「你没有操作权限」`diary-delete-forbidden` +「返回」。确认调 `delete` → invalidate 列表、toast「日记已删除」、`go('/pets/{petId}/diaries')`；40300/50004 兜底 toast。 |
| 数据层 | `diary_data.dart` | `diaryListProvider`（`autoDispose.family`，`size=100`）、`diaryDetailProvider`（`autoDispose.family`）；展示工具 `diaryListDateLabel`/`diaryDetailDateLabel`（含中文星期）、`diaryPreview`、`canEditDiary`。 |
| Mock | `mock_store.dart`（本批未改） | 既有 `_diaryList/_createDiary/_diaryDetail/_updateDiary/_deleteDiary` 已与契约 §7 一致：创建 201、空/超 2000 → 10005、跨家庭/不存在 → 50004、非创建者且非管理员 → 40300、删除 204；种子 7001–7006。本批仅复用，无新增 Mock 分支、未改契约。 |
| 共享复用 | `SectionCard`/`InfoRow`/`RoleChip`/`SheetHandle`/`ErrorRetryView`/`AppBottomNav`/`AppColors·AppSpacing·AppRadius` | 无新增依赖、无 URL 字面量；错误统一走 `ApiException.userMessage`。 |

## 2. 关键决策

1. **契约优先，剔除设计稿中契约没有的能力**：契约 §7 的 Diary 仅有 `content`，设计稿的「标题」「存草稿」「同步状态」「事件分类」「照片附件」一律**不实现、不伪造**。FIG.29 因此去掉标题输入与草稿按钮，FIG.31 说明改为纯文字。
2. **编辑复用 `/diaries/new?id=`，不新增路由**：既满足「编辑」需求又不破坏 32 条路由表；`/diaries/new` 与 `/diaries/quick` 为静态段，声明在 `/diaries/:diaryId` 之前，避免被参数路由吞掉（沿用既有顺序）。
3. **FIG.31 以「路由 + 弹层形态」实现**：`/diaries/quick` 是既有路由，不能改成 `showModalBottomSheet` 调用；改为在路由页内绘制遮罩 + 底部圆角卡片（`SheetHandle` 等复用），视觉与交互等同弹层，且保留独立可深链路由。
4. **省略「同一天 N 张照片」自动统计**：日记 `createdAt` 与照片 `shotDate` 语义不同源，自动计数会误导；按计划仅保留「去看相册」入口，不伪造关联数。
5. **无 path 宠物参数时用 `currentPetIdProvider`**：`/diaries/new`、`/diaries/quick` 无 `:petId`，以列表页回写的当前宠物为准，缺省回退家庭首个宠物；宠物以只读 chip 展示，不提供切换（避免与归属校验冲突）。
6. **权限前端镜像、不替代鉴权**：`canEditDiary = isAdmin || createdBy==myUserId` 仅控制编辑/删除入口可见性；40300 服务端兜底，前端条件不当作鉴权。
7. **列表单页 `size=100`**：与相册一致，种子规模远小于 100；超 100 篇仅显示提示，暂不做滚动分页。
8. **避免重复 Key**：详情页 AppBar「编辑」与正文「编辑」同时在设计稿出现，分别用 `diary-edit-top` 与 `diary-edit`，防止同一子树重复 Key 崩溃。
9. **宠物档案页「日记」分段直连（批次后小改）**：`PetSegments` 中间「日记」段原为无回调占位（早于 E-2），本批内未改宠物模块。批次收尾后按用户要求「顺手做」补齐：`PetSegments` 新增可选 `onDiaryTap` 并给该段加 `Key('segment-diary')`，`PetDetailPage` 传入 `context.push('/pets/:petId/diaries')`；未改路由表、未新增依赖。

## 3. 验证证据

- `flutter analyze`：0 error / 0 warning / 34 info（全部为 `package:flutter/material.dart` 弃用提示；较 E-1 的 33 条 +1，来自新增 `diary_pages.dart`）。
- `flutter test`：93 项全部通过（较 E-1 的 73 项 +20：E-2 widget 14 + contract 5，另有 1 项宠物档案「日记」分段跳转测试后续补充）。
  - `test/widgets/diary_pages_test.dart`（14 项）：FIG.28 倒序/日期/预览/作者与「可编辑」仅本人；空态；成员在他人宠物无「可编辑」、在自己日记有；FIG.29 新建（trim 后提交、回列表 +1、toast）与空内容拦截、编辑预填并 PATCH、成员编辑他人被 40300 拦截；FIG.30 详情（日期/正文/作者/本人记录/编辑·删除·去看相册）与成员只读态、他人不显示本人记录、50004 错误态；FIG.31 快速写日记弹层展示并保存 +1；FIG.32 确认删除后列表 −1 与成员无权限。
  - `test/contract/mock_contract_test.dart`「日记 CRUD（E-2）」（5 项）：创建 201 自动记录作者并 trim；空/超 2000 → 10005；更新（管理员/本人成功、他人 40300、`updatedAt>createdAt`）；本人删除 204 后再查 50004；成员删他人 40300、不存在 50004。每例用 `MockStore.forTest(seed: 7)` 新建实例，不与既有「日记与日期」用例重复。
- 模拟器 emulator-5554 实机验收（截图 `.acceptance/e/13–19`，成员 13900002222 阿May，宠物 咪咪(101)/旺财(102)）：
  - `13-fig28-diary-list.png` 列表「按创建时间倒序 · 共 4 篇」，日期含星期，仅阿May 本人那篇显示「可编辑」，小林三篇无标记。
  - `14-fig29-diary-create.png` 写日记：取消/标题、当前宠物 咪咪、正文 0/2000、说明卡、保存日记；**无标题、无草稿**。
  - `15-fig30-diary-detail.png` 本人 7006 详情：日期、正文、`阿May · 成员 · 本人记录`、创建于、编辑/删除/去看相册、AppBar 编辑。
  - `16-fig31-diary-quick.png` 快速写日记弹层：遮罩 + 底部卡片「今天记点什么？」「给咪咪 · …」、正文 0/2000、取消/保存。
  - `17-fig32-diary-delete.png` 删除确认卡：「删除这篇日记？」「删除后无法恢复。相册里同一天的照片不受影响。」+ 正文预览 + 保留/删除。
  - `18-after-delete-diary-list.png` 确认删除后：4→3 篇，toast「日记已删除」，余下均为小林（无「可编辑」）。
  - `19-fig29-diary-edit.png` 编辑预填：编辑日记 · 当前宠物 旺财 · 原正文 · 29/2000 · 保存修改（证明 `?id=` 复用路由）。
  - `20-fig12-diary-segment.png`（批次后补充）：宠物档案「咪咪」页点中间「日记」分段 → 直达 `/pets/101/diaries`，顶部「日记 咪咪」、共 4 篇、底部「日记」Tab 选中；uiautomator 显示该分段 `clickable=true`。

## 4. 遗留 / 下一步

- **已知入口缺口已闭环**：宠物档案页（`PetSegments`）中间的「日记」分段已接 `onDiaryTap`，点击直达 `/pets/:petId/diaries`（见决策 9、截图 `20`）；此前仅能经「相册 → 底部导航日记 Tab」进入。
- 列表单页 `size=100`；日记总量超过 100 时需补滚动分页。
- 契约无「标题/草稿/分类/附件」，均未实现；如后续契约升级再加。
- **FIG.19–22 识别相关页保持占位**，未接端侧识别、未伪造识别分数或「已启用」状态。
- 按步骤闸门：E-2（FIG.28–32）完成，停机等确认；不以本报告自动开工识别或后端联调。
