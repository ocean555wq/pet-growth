# D 步批次三报告：参考样本登记与管理（FIG.17–18）

日期：2026-12-02
范围：FIG.17 参考照片登记/管理、FIG.18 样本未达门槛；FIG.19–22 与 FIG.23+ 保持占位。
约束：仅 Android / debug；全部接口走 Mock；不改 `docs/api-contract.md`（V1.3 冻结）；不改路由表（复用既有 32 条）；不加依赖；不引入端侧模型；不做照片上传。

## 1. 完成内容

| 设计 | 实现 | 说明 |
| --- | --- | --- |
| FIG.17 参考样本 | `SampleListPage`（`/pets/:petId/samples`） | `pathParameters['petId']` 取宠物；`sampleListProvider(petId)` 一次拉取 `page=1,size=100`；`recognizeConfigProvider` 读 §8 配置。当前宠物卡：缩略图、名称、类型/品种标签、徽标「已登记 N / min」（达标绿 / 未达标琥珀）、进度条、说明「建议 10 张，覆盖不同角度、光线与背景 / ≥ N 张可用」。样本网格以页内序号 `S-01…` 标注（非样本 id），复用 `PhotoImage`。 |
| 样本移除 | `_removeSample` | 仅 ADMIN 或样本 `createdBy == 当前用户` 时显示 X；点 X 直接 DELETE（无二次确认）。成功/幂等 204：invalidate 样本列表、宠物详情、家庭概览、可选照片，toast「已移除样本」；40300 → 「仅管理员或创建者可移除」，其余走 `ApiException.userMessage`。 |
| 样本登记 | 尾随「+」→ `_SamplePickerSheet` | `showAppSheet` 底部弹层列出该宠物时间轴中 `!isSample` 的照片；点击即 POST 登记，成功关弹层、刷新并 toast「已登记为参考样本」；50002 → 「该照片已登记为参考样本」；无候选 → 「暂无可选照片（相册中的照片都已登记）」。登记说明「只使用人工确认过的照片做样本；识别结果不会自动加入。」 |
| 识别状态卡 | `_StatusSection` | 「参与识别」开关恒为关且禁用，注明「端侧识别 V1 暂缓（D9），样本仍可登记与移除」；模型「模型未接入（V1 暂缓）」；版本读 `modelVersion`（`pet-emb-v1-int8`，读取失败可重试）；缓存「本机未缓存特征（V1 暂缓）」；「重新生成特征」按钮禁用并附注 D9 暂缓。不出现「特征已缓存本机」「模型 2.9MB」等 V1 不具备的状态。 |
| FIG.18 未达门槛 | 同一 shell（`/samples/insufficient` 与 `/samples` 共用） | 状态由 `Pet.recognizable` 驱动：琥珀徽标、进度、 「还差 K 张达到最低门槛」+「未达门槛」；提示卡「样本不足，识别暂停。该宠物样本达到最低门槛后才会启用识别；在此之前照片仍可手动选择归属。」（门槛按单只宠物判定，非全家）；样本网格 + 内嵌「可选的相册照片」横条（同一登记交互）；说明「照片占画面较小或有多只宠物同框时，不适合作为参考样本。」；达标后样本/宠物详情失效重取即回到 FIG.17 形态，无独立成功页。 |
| FIG.12 分段条 | `PetSegments` 增加点击 | 「相册」→ `/pets/{id}/photos`，「识别样本」→ `/pets/{id}/samples`；视觉结构不变，「日记」不动。 |
| 数据层 | `sample_data.dart` | `sampleListProvider`、`recognizeConfigProvider`、`availablePhotosProvider` 均为 `autoDispose.family/autoDispose`；错误统一抛出 `ApiException`，页面用 `ErrorRetryView` 展示。 |
| 共享复用 | `SectionCard`、`InfoRow`、`PhotoImage`、`ErrorRetryView`、`showAppSheet`、`RoleChip`、`AppColors/AppSpacing/AppRadius` | 无新增依赖、无 URL 字面量。 |

## 2. 关键决策

1. **FIG.19–22 本批暂缓**：照片上传依赖 `image_picker`（新增依赖，超出本批约束），照片详情/相册/日记属后续批次；端侧识别模型已在 D9 否决 `tflite_flutter`。因此不实现、不伪造识别分数/结果，占位页原样保留。
2. **达标状态以 `Pet.recognizable` 为准**：契约 §5.1 明确门槛由服务端单只宠物判定；前端不用 `sampleCount >= sampleMinCount` 自行推断页面状态，数字比较仅用于展示「还差 K 张」。
3. **开关与「重新生成特征」禁用**：V1 不接模型、不生成/缓存特征（D9）。开关置灰 + 文案说明，避免出现可点但无效果的控件；按钮同样禁用并注明暂缓。
4. **FIG.18 复用同一页面**：两种形态共用 `_SamplePageShell`，仅按 `recognizable` 分支渲染；`/samples/insufficient` 路由保留以维持 32 条路由表不变，两路由进入同一内容；达标后无需跳转即自动回到 FIG.17 形态。
5. **删除权限前端镜像**：显示条件 `isAdmin || sample.createdBy == session.userId`；角色取 `familyOverviewProvider`，当前用户 id 取 `sessionControllerProvider.state.userId`；服务端 40300 仍兜底，前端条件仅控制入口可见性，不替代鉴权。
6. **`size=100` 单页拉取**：服务端分页上限 100，种子与预期家庭样本规模远小于 100，FIG.17/18 一页即可覆盖；不做翻页以免引入不必要的滚动加载状态，数据量增长后再评估。
7. **候选照片就地过滤**：用时间轴 `page=1,size=100` 后过滤 `!isSample`，不新增接口；与契约中「样本来自人工确认照片」一致。
8. **不渲染 FIG.18 伪占位格**：未达门槛时样本数可能很少，网格只画真实样本 + 「+」，不补设计稿里的灰色空格，避免视觉上暗示不存在的样本位。
9. **样本序号为页内序号**：`S-xx` 为展示序号而非 `sample.id`（id 不对用户暴露），与设计稿一致。
10. **失效范围**：新增/移除后 invalidate `sampleListProvider`、`petDetailProvider`、`familyOverviewProvider`、`availablePhotosProvider`，保证徽标、家庭宠物行与候选列表同步；不使用本地乐观列表。
11. **30001 统一处理**：样本页 `ref.listen(petDetailProvider)`，30001 时 toast「宠物不存在或已删除」并返回；错误占位同文案。

## 3. 验证证据

- `flutter analyze`：0 error / 0 warning / 32 info（全部为 `package:flutter/material.dart` 弃用提示；较批次二 +1，来自新增测试文件）。
- `flutter test`：56 项全部通过（新增 7 项：6 widget + 1 contract）。
  - `test/widgets/sample_pages_test.dart`（6 项）：管理员看到全部样本移除入口；成员仅看到自己创建的样本入口；弹层选照片登记并刷新（校验 `add(petId, photoId)` 参数与 6/5、S-06）；FIG.18 差额/暂停提示/无可用照片空态；V1 禁用开关与重新生成、且不伪造缓存文案；FIG.12「识别样本」分段跳转。
  - `test/contract/mock_contract_test.dart`（+1 项）：普通成员删除他人创建的样本返回 403/40300。50002 重复登记与删除幂等 204 批次一已有覆盖，本批复核未改动。
- 模拟器 emulator-5554 实机验收（截图 `.acceptance/d/19–25`，管理员 13800001111 / 成员 13900002222）：
  - `19-fig17-admin.png` 管理员样本页：徽标「已登记 5 / 5」、满进度、S-01…S-05 均带 X、状态卡禁用。
  - `20-fig17-add-picker.png` 点「+」打开底部弹层：候选照片带「可选」角标。
  - `21-fig17-added.png` 选一张后：6 / 5、新增 S-06、toast「已登记为参考样本」。
  - `22-fig17-removed.png` 点新样本 X：回到 5 / 5、toast「已移除样本」。
  - `23-fig18-insufficient.png` 管理员进旺财：琥珀「已登记 3 / 5」、 「还差 2 张达到最低门槛」、暂停提示、「可选的相册照片」空态。
  - `24-fig17-member-own.png` 成员进咪咪：仅 S-05（成员创建）带 X，其余无 X。
  - `25-fig18-no-available.png` 成员进旺财：无任何 X、空候选、未达门槛提示。
- Mock 为内存态：截图 24/25 前重登成员并重启 App，种子数据（5/3 张样本）完整还原，与接口返回一致。

## 4. 遗留 / 下一步

- FIG.19–22（照片上传、照片详情、相册、日记）仍为占位，需先确定上传依赖与端侧识别方案。
- FIG.23+（底部相册/日记正式页）仍为占位。
- 识别开关、模型与版本为只读展示；接入模型后需补充开关持久化与特征生成流程。
- 已知非阻塞项沿用：C-9 解散后数据保留期待产品确认。
- 「可选的相册照片」与弹层均按时间轴首页 100 张过滤；相册总量超出 100 时后续需翻页加载候选。

按步骤闸门，批次三完成，等待确认后再进入下一批，不以本报告自动开工。
