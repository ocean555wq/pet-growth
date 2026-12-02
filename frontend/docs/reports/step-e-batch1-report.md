# E 步批次一报告：相册（FIG.23–27）

日期：2026-12-02
范围：FIG.23 成长时间轴、FIG.24 照片详情、FIG.25 编辑照片、FIG.26 删除照片、FIG.27 上传失败重试；FIG.19–22 与 FIG.28–32 保持占位。
约束：仅 Android / debug；全部接口走 Mock（`USE_MOCK` 默认 true）；不改 `docs/api-contract.md`（V1.3 冻结）；不改路由表（复用既有 32 条）；不加依赖（`image_picker 1.1.2` 已在 pubspec）；不引 `tflite_flutter`、不接端侧识别；业务代码无 URL 字面量、错误提示统一 `ApiException.userMessage`。

## 1. 完成内容

| 设计 | 实现 | 说明 |
| --- | --- | --- |
| FIG.23 成长时间轴 | `AlbumTimelinePage`（`/pets/:petId/photos`） | `pathParameters['petId']` 取宠物；`photoTimelineProvider(petId)` 一次拉取 `page=1,size=100`；`didChangeDependencies` 回写 `currentPetIdProvider`。头部「按拍摄日期降序 · 最早—最晚」+「共 N 张」；三分段「全部 N / 参考样本 N / 我上传 N」；按月分组 3 列网格，照片角标「MM.DD」+ 样本绿标「样本」；`RefreshIndicator` 下拉重取；空态 `album-empty`；超 100 张显示继续加载提示。AppBar 右上上传入口 `album-upload`。 |
| FIG.24 照片详情 | `PhotoDetailPage`（`/photos/:photoId`） | 深色背景、`InteractiveViewer` 缩放查看 `PhotoImage`；信息面板：拍摄日期、样本标、所属宠物/尺寸（W×H 或「未记录」）/大小/描述（无则「无」）/上传者（已移出成员附「（已移出成员）」）/上传时间。`isAdmin || createdBy==myUserId` 才显示「编辑」「删除」，否则提示「仅上传者或管理员可编辑、删除这张照片。」；50001 `ref.listen` → toast + 退回。 |
| FIG.25 编辑照片 | `PhotoEditPage`（`/photos/:photoId/edit`） | 预填拍摄日期/归属宠物/描述；仅把「变更过的字段」放进 PATCH（`shotDate` yyyy-MM-dd、`description` trim、`petId`），无变更 → toast「未修改任何内容」；样本照片改归属宠物时前置拦截弹窗「照片已关联参考样本」（「知道了」/「去样本页」）；50003 → 同弹窗兜底；40300 → 「仅上传者或管理员可编辑这张照片」；成功 invalidate 详情/新旧顺序时间轴/宠物详情并 toast「照片已更新」，`canPop ? pop : go('/photos/{id}')`。 |
| FIG.26 删除照片 | `PhotoDeletePage`（`/photos/:photoId/delete`） | 黑色底 + `ImageFiltered` 模糊背景 + 底部确认卡；样本照片 →「这张照片已关联参考样本」+「去样本页」（`photo-goto-samples`）；无权限 →「你没有操作权限」；正常 → 危险按钮「确认删除」`photo-confirm-delete` / 取消 `photo-cancel-delete`；成功 invalidate 时间轴/宠物详情/详情，toast「照片已删除」，`go('/pets/{petId}/photos')`；50003/40300 兜底 toast。 |
| FIG.27 上传失败 | `UploadFailedPage`（`/upload/failed`）+ 上传流程 | 相册上传入口 `pickImage(gallery)` → 校验扩展名 {jpg,jpeg,png,heic} 与 ≤10MB → `uploadFileStore` 落暂存副本 → 底部确认弹层（预览、文件名·大小、归属宠物 ChoiceChip、拍摄日期、描述 ≤300、幂等说明）→ `photoRepository.upload(...)`。**任意上传失败**（含 422/50201）都写入 `pendingUploadProvider` 并 `push('/upload/failed')`，保留暂存文件、不清队列；失败页 banner「上次上传没有完成」+ `upload-failed-reason`（`ApiException.userMessage`）、预览、信息卡（文件/归属宠物/拍摄日期/描述/请求 ID）、「再次保存」`upload-retry`（复用同一 `clientRequestId`）/「放弃这次上传」`upload-discard`；无待重试 → 空态 `upload-failed-empty`。 |
| 数据层 | `album_data.dart` | `photoTimelineProvider`、`photoDetailProvider`（`autoDispose.family`）；`GalleryPicker`/`DeviceGalleryPicker` + `galleryPickerProvider`；`UploadFileStore`/`DeviceUploadFileStore` + `uploadFileStoreProvider`；`PendingUpload` + `PendingUploadController` + `pendingUploadProvider`；`newClientRequestId()`（自实现 UUID v4）；`formatFileSize`/`albumDateLabel`/`albumMonthLabel`/`albumDayBadge`/`albumRangeLabel` 等展示工具。 |
| Mock | `mock_control.dart` / `mock_store.dart` | `MockControl.failNextUploadOnce()` 一次性开关（优先于随机）；`_uploadPhoto` 在参数校验之后才按契约 §11 施加 10% 概率 50201，非法请求不被 50201 掩盖；`resetForTest` 一并清零。 |
| 调试入口 | `debug_page.dart` | 新增「上传（E 步验收）→ 下次上传失败一次」，注明「下一次上传返回 422 50201，用于验证 FIG.27」。 |
| 共享复用 | `SectionCard`、`InfoRow`、`RoleChip`、`showAppSheet`、`ErrorRetryView`、`PhotoImage`、`AppBottomNav`、`AppColors/AppSpacing/AppRadius` | 无新增依赖、无 URL 字面量；错误统一走 `ApiException.userMessage`。 |

## 2. 关键决策

1. **先读后写 + 批次闸门**：E-1 计划（页面→文件→决策）经确认后才写码；本批完成即停机报告，不自动进入 E-2 日记，不接识别或后端联调。
2. **50201 冲突以契约为准（相对计划决策 6 的偏差）**：契约 §11 规定上传有 10% 概率返回 422/50201，而设计稿 FIG.27 是「上传失败可重试」。本批统一为「**任何上传失败（含 50201）都进入 FIG.27 待重试队列**」，重试复用同一 `clientRequestId` 保证幂等不重复创建；为可确定复现 50201，新增调试面板一次性开关。此项相对计划决策 6（拟对 50201 特殊处理）的偏差在此记录——采用契约口径，不做特殊分支。
3. **不改契约 / 路由表 / 依赖**：32 条路由与 `/photos/:id`、`/photos/:id/edit`、`/photos/:id/delete`、`/upload/failed` 原样复用；`image_picker 1.1.2` 已在 pubspec 直接使用；未引 `tflite_flutter`；未新增任何依赖。
4. **业务代码无 URL 字面量**：所有请求经 repository → `ApiPath` 拼装，页面不出现路径字符串。
5. **权限前端镜像不替代鉴权**：`isAdmin || createdBy==myUserId` 仅控制编辑/删除入口可见性；40300/50003 服务端兜底，前端条件不当作鉴权。
6. **样本不可改归属/删除**：样本照片改归属宠物前置拦截「去样本页」；删除页对样本直接展示阻断态；最终以 50003 兜底，避免过早把无效请求打到服务端。
7. **拉取口径 `size=100` 单页**：服务端分页上限 100，种子规模远小于 100；超 100 张显示继续加载提示，暂不做二分页滚动加载，数据量增长后再评估。
8. **上传服务抽象便于测试**：`GalleryPicker`、`UploadFileStore` 均为接口 + 设备实现 + Provider 覆盖；widget 测试用假实现，不触碰插件与真实文件系统。
9. **暂存文件生命周期**：选取后落地到应用文档目录的暂存副本；失败保留供重试，成功或放弃才删除，避免失败后源被系统清理导致无法重试。
10. **幂等请求 ID 自实现**：`Random.secure` 生成 UUID v4（版本/变体位正确），不引 `uuid` 包；失败页展示请求 ID 便于核对同一次重试。
11. **错误文案统一**：所有网络/服务端错误显示 `ApiException.userMessage`；30001 在相册页与详情页统一「宠物不存在或已删除」并退回；50001「照片不存在或已删除」。
12. **AppBar 标题配色修正**：详情页深色 AppBar 继承到深色 `appBarTheme.titleTextStyle` 导致标题不可见，显式设置白色 `titleTextStyle` 修正（验收中发现，仅样式，不影响逻辑）。

## 3. 验证证据

- `flutter analyze`：0 error / 0 warning / 33 info（全部为 `package:flutter/material.dart` 弃用提示；较批次三 +1，来自新增测试文件）。
- `flutter test`：73 项全部通过（较批次三 56 项，新增 17 项：12 widget + 5 contract）。
  - `test/widgets/album_pages_test.dart`（12 项）：FIG.23 按月分组/三分段计数/点格进详情；FIG.24 信息与权限（上传者或管理员可见编辑删除，他人只读提示）；FIG.24 样本标展示；FIG.25 仅改描述保存、样本改归属被拦截；FIG.26 正常删除；FIG.26 样本/无权限阻断；FIG.23 上传成功（45→46、toast「照片已上传」）；FIG.27 失败进队列并复用同一 `clientRequestId` 重试（两次调用同一 ID）；FIG.27 放弃清队列删暂存。
  - `test/contract/mock_contract_test.dart`「照片详情与权限（E-1）」（5 项）：跨家庭详情 50001；成员 PATCH/DELETE 他人照片 40300；PATCH 目标宠物不存在 30001；DELETE 后 GET 50001；`failNextUploadOnce` 上传 422/50201 后同 `clientRequestId` 重试成功（id ≥ 9049）。每例用 `MockStore.forTest(seed: 7)` 新建实例。
- 模拟器 emulator-5554 实机验收（截图 `.acceptance/e/00–12`，成员 13900002222 阿May）：
  - `00-launch.png` 冷启动落到家庭空间（会话保持）。
  - `02-fig23-timeline.png` 时间轴：「按拍摄日期降序 · 2026.09 — 2026.11」「共 45 张」、分段「全部 45 / 参考样本 5 / 我上传 9」、11 月 26 张分组、样本绿标与日期角标。
  - `03-fig23-samples-tab.png` 参考样本 5 张（11.28/11.27/11.25/11.24/11.23）。
  - `04-fig23-mine-tab.png` 我上传 9 张，按 11/10/9 月分组。
  - `01-fig24-detail.png` 照片 #9025 详情：白字标题、日期/咪咪/2048×1536/1.5MB/描述/上传者/上传时间，编辑·删除按钮可点。
  - `05-fig25-edit.png` 编辑页：预填、输入描述「window cat」10/300。
  - （保存后）描述变为「window cat」并 toast「照片已更新」。
  - `06-fig26-delete.png` 正常删除确认「删除这张照片？」+「确认删除」/「取消」。
  - `07-after-delete-album.png` 确认后：45→44 张、我上传 9→8、toast「照片已删除」。
  - `08-fig26-delete-sample.png` 样本 #9005 删除被阻断「这张照片已关联参考样本」+「去样本页」。
  - `09-fig27-upload-confirm.png` 上传确认弹层：预览、`1000000024.png · 640 KB`、归属 咪咪/旺财、拍摄日期 2026.12.02、描述 0/300、幂等说明。
  - `10-fig27-arm.png` 调试面板「下次上传失败一次」→ toast「已设置：下一次上传返回 50201」。
  - `11-fig27-upload-failed.png` 上传失败页：banner「上次上传没有完成」+「文件过大或格式不支持」、文件/归属宠物/拍摄日期/描述「未填写」/请求 ID、「再次保存」/「放弃这次上传」。
  - `12-fig27-retry-success.png` 再次保存成功：45→46 张、我上传 9→10、新增「2026 年 12 月」分组、toast「照片已上传」（同一请求 ID 未重复创建，仅 +1）。
- 说明：`11` 中失败原因显示为「文件过大或格式不支持」，与客户端本地校验**共用**契约 `ErrorCode.uploadRejected(50201)` 的同一 `userMessage`；这是契约给定文案，非新造，记录备查。
- Mock 为内存态：失败页重试同一 `clientRequestId` 成功后总数恰为 +1（46），证明幂等生效。

## 4. 遗留 / 下一步

- **E-2 日记（FIG.28–32）未开工**，待本报告确认后再做；FIG.19–22 与日记占位页（`recognize_pages.dart` / `diary_pages.dart`）原样保留，不伪造识别分数或「已启用」状态。
- 时间轴/候选单页 `size=100`；相册总量超过 100 时需补翻页加载。
- 详情页「尺寸」在服务端未记录时显示「未记录」，不推断真实像素。
- 50201 与本地校验共用「文件过大或格式不支持」文案，如需服务端专属措辞待产品/契约确认。
- 已知非阻塞项沿用：C-9 解散后数据保留期待产品确认。

按步骤闸门，E-1 完成，等待确认后再进入 E-2，不以本报告自动开工。
