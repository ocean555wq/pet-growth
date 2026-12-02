# Android 端侧宠物识别

到两只宠物各自的「识别样本」页，从成长照片登记参考照，达到门槛后点「生成本机特征」。每只默认至少 5 张。在成长相册选图后点「AI 识别归属」。采纳建议还需点「上传」。无法确认时可以手动选择宠物。

样本原图和照片上传由现有后端管理。生成特征时需要下载参考照，之后选图比对使用随 App 打包的模型和 SQLite 本机缓存。更新参考照后重新生成特征。换设备也需要重新生成。两只宠物的参考照最好覆盖不同角度和光线，并避免有其他宠物同框。

模型为 LiteRT Community 发布的 MediaPipe ImageEmbedder MobileNetV3-Small，输入为中心裁剪后 224×224 的 RGB 图像，输出为 1024 维 FP32 特征。App 对每个特征做 L2 归一化，并计算与每只宠物全部参考照的平均余弦相似度。默认最高平均相似度至少为 0.78，且与另一只宠物的分差至少为 0.05，才给出建议。实际宠物的识别准确率需要使用独立照片验证。

- 模型版本 `mobilenet-v3-small-fp32-1024-v1`
- 模型来源和许可证 [LiteRT Community 模型卡（Apache-2.0）](https://huggingface.co/litert-community/MediaPipe-ImageEmbedder-MobileNet-V3-Small)
- 模型 SHA-256 `bbbb4c51a55a53905af1daec995ca1aaae355046f8839bb8c9f5ce9271394bc40`
- Android 推理依赖 [LiteRT 1.4.2](https://developers.google.com/edge/litert/android)

安装 Android SDK 和 Flutter，执行 `flutter pub get` 后，可以用下列命令连接默认的本机演示后端。

```powershell
flutter run -d emulator-5554 --dart-define=USE_MOCK=false --dart-define=API_BASE=http://10.0.2.2:18082
```
