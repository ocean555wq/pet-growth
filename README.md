# 宠物成长记录系统

Java 17、Spring Boot 3.5.16、Spring JDBC、MySQL 和 Flyway。实现账号、家庭成员、宠物档案、成长相册、日记、参考样本和识别配置接口。

## 从源码运行

准备 JDK 17、Maven、MySQL 8、Flutter SDK 和 Android SDK。在仓库根目录构建后端，再启动本机演示服务。

```powershell
mvn package
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\run-demo.ps1 -ApiPort 18082 -DbPort 13318
```

保持该窗口打开。在浏览器访问 `http://127.0.0.1:18082/actuator/health`，返回 `{"status":"UP"}` 表示后端和数据库已就绪。启动一个 Android 模拟器，在另一个终端运行以下命令。如果启动了多台设备，用 `flutter devices` 查看模拟器编号。

```powershell
cd frontend
flutter pub get
flutter run -d emulator-5554 --dart-define=USE_MOCK=false --dart-define=API_BASE=http://10.0.2.2:18082
```

Windows 的 `启动项目.cmd` 适用于已准备好演示 APK 和专用模拟器的环境。它读取 `demo/pet-growth-debug.apk`，通过 `PET_GROWTH_ANDROID_RUNTIME` 或项目内的 `android-runtime/` 查找预配置的 SDK 和 `PetGrowth_Live33` 模拟器。


| 开发账号 | 手机号 | 密码 | 角色 |
| --- | --- | --- | --- |
| 小林 | `13800001111` | `abc12345` | 管理员 |
| 阿May | `13900002222` | `abc12345` | 普通成员 |

两个账号都属于“小院一家”，可看到咪咪和旺财。账号由 `demo` 配置初始化。数据库保存 BCrypt 密码摘要，数据库口令和 JWT 密钥由启动脚本随机生成并保存在项目本地。再次启动会复用 `data` 中的数据。交接源码时保留 `.gitignore` 中的 `data/` 排除项。

## 用 AI 识别咪咪和旺财

1. 把两只宠物的照片各自上传到成长相册，手动选对归属。再分别进入「家庭 → 宠物 → 识别样本」，每只至少登记 5 张，点「生成本机特征」。
2. 在相册选一张新照片，点「AI 识别归属」。核对建议后点「使用识别建议」，再点「上传」。无法确认时可以手动选择归属。

Android App 使用随包附带的 MobileNetV3-Small，在本机比对两只宠物的参考特征。本机特征准备好后，照片比对可以离线进行，正式上传需要连接后端。可编辑 Flutter 源码见 `frontend/`，模型出处和构建说明见 `frontend/lib/ml/README.md`。

## 在 IntelliJ IDEA 中开发

在 IDEA 中选择 **File → Open** 打开这个目录或 `pom.xml`，按 Maven 项目导入。Project SDK 和 Maven Runner JRE 选择 17 或更高版本。本机可选 `%USERPROFILE%\.jdks\jbr-17.0.12`。启动类为 `app.petgrowth.PetGrowthApplication`。

如果要从 IDEA 启动 API，先在项目目录打开 PowerShell，仅启动演示数据库并保持该窗口打开。

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\run-demo.ps1 -DatabaseOnly
```

在 IDEA 的 Run Configuration 中设置以下环境变量，两个随机值从 `data/demo-credentials.json` 复制。

| 变量 | 值 |
| --- | --- |
| `SPRING_PROFILES_ACTIVE` | `demo` |
| `DB_URL` | `jdbc:mysql://127.0.0.1:13306/pet_growth?characterEncoding=UTF-8&connectionTimeZone=LOCAL&sslMode=DISABLED&allowPublicKeyRetrieval=true` |
| `DB_USER` | `pet_growth` |
| `DB_PASSWORD` | 本地 `dbPassword` |
| `JWT_SECRET` | 本地 `jwtSecret` |

先停止正在运行的演示 API，再用 `mvn clean package` 重新构建。`run-demo.cmd` 会优先运行 `target` 下新打包的 JAR。演示脚本依赖本机的 `mysqld.exe` 和同一 MySQL 安装目录下的客户端程序。

也可以使用其他 MySQL 8 实例。先创建空数据库 `pet_growth` 并给应用账号授权，再配置 `DB_URL`、`DB_USER`、`DB_PASSWORD` 和至少 32 字节的 `JWT_SECRET`。Flyway 会在启动时执行迁移。`PORT`、`SERVER_ADDRESS`、`STORAGE_ROOT` 和 `MEDIA_PUBLIC_BASE` 可以按部署环境设置。JPEG 和 PNG 由 Java 解码。HEIC 需要本机的 `heif-convert`，可通过 `HEIF_CONVERT` 指定其路径。

## 接口与验证

接口说明见 `docs/api-contract.md`。从 `/api/v1/auth/login` 拿到 `data.accessToken` 后，访问 `/api/v1/families/current` 和 `/api/v1/pets` 时使用 `Authorization: Bearer <accessToken>`。

安装 Python 3 后，可以在已启动的演示环境执行下面的命令。脚本会注册临时测试用户并写入测试记录。

```powershell
python .\scripts\verify-api.py http://127.0.0.1:8080
```

与现有客户端联调时有三处口径需要同步。

- 应用认证使用 JWT 确认用户身份。当前有效家庭和角色通过数据库查得，所以已有 Flutter 客户端创建或加入家庭后，用原访问令牌也能继续操作。客户端传入的家庭 ID 不参与授权。
- 非法排序使用 `HTTP 400 / 10005`，与接口契约错误码表及现有 Mock 一致。照片媒体使用短时签名链接，下载时还会校验当前成员关系及家庭状态。
- 设计说明书列出 Spring Boot 4.1.3 和 MyBatis-Plus。本实现使用 Spring Boot 3.5.16 和 Spring JDBC，并以本机 MySQL 8.0 验证。照片、日记、识别样本和识别参数由服务端管理。家庭解散后保留已有照片和日记，清理周期由组内确认。
