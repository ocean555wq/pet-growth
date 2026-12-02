# F 步批次三报告：列表分页与相册样本分段（G6 / D8）

日期：2026-12-02
范围：复审报告 `frontend-gap-review.md` 中的 G6（相册 / 日记 / 样本候选一次性拉取全量）与建议 D8（相册「参考样本」分段与样本页口径一致、「我上传」不伪造数量）。F-4 会话提示、错误码展示口径统一、调试入口门控与构建变量未开工，停机等确认。
约束：仅 Android / debug；全部接口走 Mock；不改 `docs/api-contract.md`（V1.3 冻结）；路由表 32 条不变；不加依赖；业务代码无 URL 字面量；错误提示统一 `ApiException.userMessage`；契约优先于设计稿。

## 1. 完成内容

| 项 | 实现 | 说明 |
| --- | --- | --- |
| 相册时间轴分页 | `lib/features/album/album_data.dart` | 以 `AlbumTimelineState`（photos/total/page/loadingMore/loadMoreError，`hasMore` 由 `photos.length < total` 推导）替换一次性 `FutureProvider`；`PhotoTimelineController extends AutoDisposeFamilyAsyncNotifier<AlbumTimelineState, int>`，`albumPageSize = 30`，`loadMore()` 拉取下一页并按 id 去重合并；失败保留已加载数据并记录 `ApiException.userMessage`。 |
| 相册滚动加载 | `lib/features/album/album_pages.dart` | 列表接入 `ScrollController`，`extentAfter <= 240` 自动触发 `loadMore`；存在 `loadMoreError` 时暂停自动加载，需用户点「加载更多」重试（避免失败后滚动反复重发请求）。 |
| 相册底部三态 | 同上 `_buildFooter` | 加载中 spinner（`album-load-more`）/ 失败按钮显示原因可重试（`album-load-more`）/ 全部加载完成文案（`album-all-loaded`「已全部加载 · 共 N 张」）。下拉刷新同时 invalidate 时间轴与样本列表。 |
| 相册计数口径 | 同上 `_buildBody` / `_AlbumTabs` | 「全部」用 `page.total`；「参考样本」用样本接口 `total`（副标题「与样本页一致 · 共 N 张」）；「我上传」= 已加载页中 `createdBy == myUserId` 的条数，未全部加载时标签显示 `N+` 并展示 `album-mine-based-on-loaded`「基于已加载 X / 共 Y 张」，全部加载后 `+` 与说明自动消失。 |
| 相册参考样本分段 | 同上 `_SampleSection` / `_AlbumSampleTile` | 不再从已加载时间轴里过滤，改为 `watch(sampleListProvider(petId))` 渲染 `PetSample` 网格（S-01… 编号、key `album-photo-${photoId}`、点击进照片详情），计数与样本页同源，避免两处分页节奏不同导致数字不一致。 |
| 日记列表分页 | `lib/features/diary/diary_data.dart` + `diary_pages.dart` | `DiaryListState` / `DiaryListController`（`diaryPageSize = 30`）同构改造；列表 `ScrollController` + 底部三态（`diary-load-more` / `diary-all-loaded`「已全部加载 · 共 N 篇」），头部「按创建时间倒序 · 共 N 篇」取自 `total`。 |
| 样本候选分页 | `lib/features/recognize/sample_data.dart` | `availablePhotosProvider` 由一次拉全量改为 `AvailablePhotosState`（photos/scanned/totalPhotos/page/loadingMore/loadMoreError，`hasMore` 由 `scanned < totalPhotos` 推导），`availablePhotosPageSize = 30`；每页客户端过滤 `!isSample`、按 id 去重，`scanned` 累计服务端原始页条数，保证翻页推进与「是否还有下一页」判断准确。 |
| 候选两处入口 | `lib/features/recognize/recognize_pages.dart` | 样本页「可用照片」区与挑选弹层均消费新状态；有更多或出错时展示 `sample-available-more` / `sample-picker-more`「加载更多可选照片」，空态仅在确实无候选且无更多时出现。 |
| 复用 | 既有 `PhotoRepository.timeline` / `DiaryRepository.list` / `PhotoRepository.timeline` 分页参数、`AppSheet`、`AppColors`/`AppSpacing`/`AppRadius` | 未改契约、未改 Mock、未改路由、无新依赖；Mock 原已支持 page/size 并返回真实 total。 |

## 2. 关键决策

1. **计数只来自可信来源**：全部 = 服务端 `total`，参考样本 = 样本接口 `total`，我上传 = 已加载页中本人条数。未全部加载时用 `N+` 与「基于已加载」说明，不推算、不伪造服务端没有的「我上传总数」（契约未提供按上传者过滤的总数）。
2. **参考样本与样本页同源**：D8 要求两处口径一致。样本分段直接渲染 `sampleListProvider` 的 `PetSample`，而不是过滤时间轴页；代价是没有拍摄日期角标（`PetSample` 无 `shotDate`），用 S 编号与样本页对齐。
3. **失败不自动重试**：分页失败保留已加载内容，`loadMoreError` 存在期间暂停滚动自动加载，仅由用户显式点击重试，避免网络异常时滚动抖动反复请求。
4. **三处列表统一 30/页**：相册、日记、样本候选一致，便于验收与心智统一；Mock 会把 size 收敛到 1..100 并返回真实 total。
5. **去重按 id 合并**：翻页期间若有新增/删除导致的页漂移，合并时按 id 去重，避免 FlatGrid/ListView key 冲突重复渲染。
6. **分页状态随页面销毁重置**：相册 / 日记页面退出再进入从第 1 页开始，不跨页面保留分页进度；如需保留可后续引入 keepAlive，本批不做。

## 3. 验证证据

- `flutter analyze`：0 error / 0 warning / 35 info（全部为既有 `package:flutter/material.dart` 弃用提示，无新增问题）。
- `flutter test`：120 项全部通过（F-2 的 114 项 + 本批新增 6 项）。
  - `test/widgets/album_pages_test.dart` +4：
    - 「F-3 相册超过一页滚动到底逐页加载并以 total 计数」（81 张，两次加载后 `album-all-loaded`「共 81 张」，回到顶部首图仍在）。
    - 「F-3 加载更多失败保留已加载内容并可重试」（第二页注入 `serverError`：已加载 30 张保留，底部出现可重试按钮；再次拖动不自动重发；点重试后加载完成）。
    - 「F-3 我上传未全部加载时标记基于已加载」（标签 `我上传 28+`、`基于已加载 30 / 共 81 张`）。
    - 「F-3 参考样本分段计数取自样本接口并渲染样本数据」（样本 3 张：`参考样本 3`、S-01 存在、被采样照片出现在样本段、未采样照片不出现）。
  - `test/widgets/diary_pages_test.dart` +1：「F-3 日记超过一页时滚动加载下一页并以 total 计数」（35 篇：滚动后出现第 32 篇卡片与 `diary-all-loaded`「已全部加载 · 共 35 篇」）。
  - `test/widgets/sample_pages_test.dart` +1：「F-3 样本候选按页加载、过滤已登记样本且不重复」（40 张照片含 5 张已采样：第 1 页 scanned 30 / 候选 25 / hasMore；`loadMore` 后 scanned 40 / 候选 35 / hasMore false / 35 条互不重复且不含样本）。
- 模拟器 emulator-5554 实机验收（管理员 13800001111 小林，咪咪 101 共 45 张照片、5 张样本、4 篇日记；截图 `.acceptance/f3/01–08`）：
  - `01_album_initial.png` 相册首屏：`共 45 张`、`全部 45`、`参考样本 5`、`我上传 24+`，月份分组按拍摄日期降序。
  - `02_mine_partial.png` 切「我上传」：`我上传 24+`、`共 24 张`，并显示「基于已加载 30 / 共 45 张」；列表仅本人上传。
  - `03_album_all_loaded.png` 「全部」滚动到底：逐页加载至 45 张，底部「已全部加载 · 共 45 张」，最旧 09.01 可见。
  - `04_album_samples_tab.png` 切「参考样本」：`参考样本 5`、头部「与样本页一致 · 共 5 张」，S-01…S-05 与样本页同源。
  - `05_diary_list.png` 日记页：头部「按创建时间倒序 · 共 4 篇」，底部「已全部加载 · 共 4 篇」（该宠物不足一页，分页逻辑由测试覆盖 35 篇场景）。
  - `06_sample_picker_page1.png` 样本挑选弹层第 1 页：候选网格（首 30 张中 5 张已采样被过滤，剩 25 个候选），底部「加载更多可选照片」。
  - `07_sample_picker_page2.png` 点加载更多后：第二页追加、去重、已采样不出现，候选补满 40 个后按钮消失（scanned 45 ≥ total 45）。
  - `08_mine_fully_loaded.png` 全部加载后回「我上传」：`我上传 36`（无 `+`）、`共 36 张`、「基于已加载」说明消失，日期范围扩展为 2026.09–2026.11，证明部分计数到最终计数口径连贯。
  - 说明：验收中在顶部下拉会触发下拉刷新把分页重置回第 1 页，属预期行为；截图 08 通过先加载完再上滑获取。Mock 分页在进程内，重启 App 后从第 1 页开始。

## 4. 遗留 / 下一步

- **F-4（10004/20007/20008 会话提示、错误码展示口径统一、/debug 门控、构建变量）**：本批未动，停机等确认。
- 「我上传」在未全部加载时为「基于已加载」下限计数（`N+`），无法给出真实总数，系契约未提供按上传者过滤的总数；如后续契约补充相应字段再切换为精确值。
- 相册 / 日记分页状态不跨页面保留（退出再进从第 1 页开始）；如产品要求保留，可后续加 keepAlive / 缓存。
- 样本候选弹层没有「共 N 个候选」文案，因契约不提供候选总数；当前以「是否还有下一页」控制加载按钮。
- 按步骤闸门：F-3 完成，停机等确认；不以本报告自动开工 F-4。
