# F 步批次二报告：上传 / 缓存生命周期（G4、G5）

日期：2026-12-02
范围：复审报告 `frontend-gap-review.md` 中的 G4（未完成上传的可见性与覆盖保护、登出/启动清理）与 G5（上传暂存计入「我的 · 本机缓存」并随清理移除）。F-3 分页/样例分段、F-4 会话提示/错误码口径/调试入口门控与构建变量未开工，停机等确认。
约束：仅 Android / debug；全部接口走 Mock；不改 `docs/api-contract.md`（V1.3 冻结）；路由表 32 条不变；不加依赖；业务代码无 URL 字面量；错误提示统一 `ApiException.userMessage`；契约优先于设计稿。

## 1. 完成内容

| 项 | 实现 | 说明 |
| --- | --- | --- |
| 暂存统计与清空 | `lib/features/album/album_data.dart` | `UploadFileStore` 新增 `sizeInBytes()` 与 `clearAll()`；`DeviceUploadFileStore` 递归统计 `Documents/uploads` 字节数，`clearAll` 删除目录内全部实体。为 `sizeInBytes`/`clearAll` 注入 `documentsDirectory`（仅测试用），生产仍取 `getApplicationDocumentsDirectory`。 |
| 相册待重试横幅 | `lib/features/album/album_pages.dart` | 时间轴 `watch(pendingUploadProvider)`，存在 pending 时在列表首行展示 `album-pending-banner`（「上次上传没有完成」+ 失败原因 + `album-pending-retry`「去重试」→ `/upload/failed`）。 |
| 覆盖保护 | 同上 `_startUpload` | 已有 pending 时先弹 `upload-pending-conflict`：取消 / 去处理（push `/upload/failed`）/ 放弃并继续（discard 旧暂存 + clear 队列后继续选图）。不静默覆盖。 |
| 我的 · 缓存统计 | `lib/features/me/me_pages.dart` | `_readCacheSize` = `AppDatabase.getCacheSize()` + `UploadFileStore.sizeInBytes()`，各自 try/catch；`_formatBytes` 展示。 |
| 我的 · 清除缓存 | 同上 `_clearCache` | 有 pending 时先确认「清除本机缓存？」（说明会一并放弃上传）；确认后清 DB 缓存、`clearAll()` 暂存、清队列并刷新为 0 B，toast「本机缓存已清除」。 |
| 我的 · 退出登录 | 同上 `_logout` | 在原有清缓存后追加 `clearAll()` 与队列 clear，再 `sessionController.logout()`，保证换号不残留上一账号照片。 |
| 登录页兜底清理 | `lib/features/auth/login_page.dart` | `initState` 首帧后 `_clearUploadArtifacts()`：`clearAll()` + 队列 clear（均容错）。覆盖 10004 / 刷新失败等被守卫送回登录的情形；放在页面层避免 `providers.dart` → feature 的循环依赖。 |
| 启动清孤儿 | `lib/main.dart` | `database.init()` 之后 `DeviceUploadFileStore().clearAll()`（try/catch + debugPrint），进程重启遗留的暂存文件不跨会话残留。 |
| 复用 | 既有 `PendingUpload`/`PendingUploadController`、`AppSheet`、`SectionCard`/`InfoRow`、`AppColors`/`AppSpacing`/`AppRadius` | 无新依赖、未改契约、未改 Mock、未改路由表。 |

## 2. 关键决策

1. **D6 队列不跨进程**：`PendingUpload` 仅存内存（重试依赖暂存文件 + `clientRequestId`）。进程重启时上传语义已丢失，启动直接清孤儿目录，不尝试恢复跨重启队列；避免在无服务端查询能力时伪造「待重试」状态。
2. **D7 缓存统计在页面层组合**：`AppDatabase` 保持只统计 `cached_file`；暂存目录大小由 `MePage` 叠加 `UploadFileStore.sizeInBytes()`，避免数据层引入文件 IO。
3. **登录页首帧兜底清理而非全局回调**：10004/刷新失败最终都会回 `/login`，在登录页 `initState` 清一次即可覆盖；不改 `ApiClient.onAuthLost` 链路，也避免 `providers.dart` 反向依赖 `album_data.dart`。
4. **覆盖保护三选一**：`取消`（不动）/`去处理`（跳失败页）/`放弃并继续`（丢弃旧暂存后重新选图）。选择弹窗而非自动覆盖，对应复审报告「不静默覆盖」。
5. **手动清缓存与 pending 联动**：清缓存若仍有 pending 需二次确认，确认后连暂存与队列一起清，避免页面出现指向已删除文件的 pending。
6. **登录页调试入口仍仅 `kDebugMode`**：与 F-1 保持一致，F-4 统一门控时再处理。

## 3. 验证证据

- `flutter analyze`：0 error / 0 warning / 35 info（全部为既有 `package:flutter/material.dart` 弃用提示，无新增问题）。
- `flutter test`：114 项全部通过（F-1 的 104 项 + 本批新增 10 项）。
  - `test/widgets/album_pages_test.dart` +3：失败后返回相册显示 `album-pending-banner` 并可回到失败页；存在 pending 时再次上传弹 `upload-pending-conflict` 且 picker 不再调用；「放弃并继续」丢弃旧暂存并重新选图（picker 调用 2 次、确认弹层出现）。
  - `test/widgets/family_space_test.dart` +4：缓存大小含暂存（1024+1024 → 2.0 KB）；清除缓存同时清暂存并刷新 0 B；有 pending 时清缓存需确认且清后队列为空；退出登录清暂存、DB 缓存与安全存储，队列清空。
  - `test/upload_file_store_test.dart` +2：注入临时目录验证 stage 复制、`sizeInBytes` 累加、`discard`/`clearAll` 归零且目录为空。
  - `test/widgets/auth_pages_test.dart` +1：登录页挂载即清空暂存与 pending 队列。
- 模拟器 emulator-5554 实机验收（截图 `.acceptance/f2/01–09`，管理员 13800001111 小林）：
  - `01-debug-arm-upload-fail.png` 调试面板「下次上传失败一次」→ toast「已设置：下一次上传返回 50201」。
  - `02-upload-failed.png` 上传 640 KB 图片返回 422/50201 → FIG.27 失败页：原因、文件、归属、拍摄日期、请求 ID、「再次保存」/「放弃这次上传」。
  - `03-album-pending-banner.png` 返回时间轴：顶部 `album-pending-banner`「上次上传没有完成」+「去重试」，列表仍为 46 张。
  - `04-upload-conflict-dialog.png` 再次点上传：`upload-pending-conflict`「尚有未完成的上传」，取消 / 去处理 / 放弃并继续，未启动选图。
  - `05-me-cache-with-pending.png` 我的页「清除本机缓存 639.7 KB」：pending 暂存（640 KB 图片）计入缓存。
  - `06-clear-cache-confirm.png` 点清除：二次确认「清除本机缓存？还有未完成的上传，清除缓存会一并放弃这次上传。」
  - `07-cache-cleared.png` 确认后「0 B」；返回相册横幅消失。
  - `08-logout-with-pending.png` 再次制造 pending 后退出登录：确认弹层（「本机缓存会一并清除」），缓存仍显示 639.7 KB。
  - `09-failed-empty-after-logout.png` 重新登录后进入 `/upload/failed`：空态「没有待重试的上传」；`run-as` 检查 `app_flutter/uploads` 目录为空，登出清理生效。
  - 说明：验收中从调试页按返回键会退出 Activity，新 Activity 重建 Dart isolate 导致 `MockControl` 的静态「失败一次」开关丢失（Mock 状态均在进程内）；因此失败注入改为登录后用调试面板路由列表进入相册，过程中不离开当前 isolate。此为 Mock 验收辅助的特性，非业务回归。

## 4. 遗留 / 下一步

- **F-3 相册分页 / 样例分段、F-4 会话提示/错误码口径/调试入口门控与构建变量**：本批未动，停机等确认。
- 上传队列按 D6 不跨进程持久化；若后续要求「杀进程后续传」，需契约支持待办查询，当前不伪造。
- 「我的」页缓存大小只在进入页面时读取；清理后刷新一次。若后续缓存来源增多，再考虑统一监听。
- 按步骤闸门：F-2 完成，停机等确认；不以本报告自动开工 F-3 / F-4。
