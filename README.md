# 健迹 FitForge (iOS 原生版 · Flutter)

专为 **iPhone / iOS** 打造的独立离线健身记录应用（纯原生 Flutter 引擎渲染，**完全不依赖浏览器**），深度融合 **Apple Fitness（苹果健身）** 视觉与交互语言，并整合 GitHub 热门开源项目（`openGym`、`Liftosaur`、`wger`、`lyftr`、`SparkyFitness`）的硬核力量追踪功能。

## 核心亮点与易用性重构

1. **极简 3 标签磨砂玻璃导航**：只有 **摘要** · **体能训练** · **趋势与奖章**，日常打开零负担；配片、1RM、TDEE、HIIT、动作百科与设置优雅收纳在「工具箱」半屏抽屉中。
2. **Apple Fitness 三色活动圆环**：纯黑 OLED 底色 + 22px 苹果深灰大圆角卡片 + 7 日小圆环周条 + 动态闭合三环（活动红 `#FA114F` · 锻炼绿 `#92E82A` · 活力补水青 `#00D4FF`）。
3. **单手顺手聚焦训练 HUD**：彻底摒弃繁琐小表格！大号触感 `−` / `+` 步进器调重量和次数、上次参照、渐进超负荷一键应用、大号酸橙绿 (`#A6FF00`)「完成本组」胶囊按钮 + 底部自动滑出磨砂环形休息倒计时。
4. **复刻 iOS 18 费力程度 1–10 动态评级页**：训练结束滑动 10 格能量条，整屏背景色从轻松绿平滑过渡到活力蓝、深邃紫与品红，确认后呈现三环闭合总结。
5. **完整体测、饮食与深度趋势**：14 天方向箭头趋势卡、单动作 1RM 进步曲线、近 8 周胶囊容量图、交互式解剖肌群恢复地图、金属光泽矢量奖章墙、体重 7 日趋势均线、10 项围度、快捷饮食宏量与饮水打卡、JSON/CSV 本地备份。

## 无 Mac（纯 Windows 电脑）安装到 iPhone 指南（最简单）

不需要买 Mac，也不用装虚拟机，用 **GitHub 免费云端 macOS** 编出 `.ipa`，再用 Windows 签名工具一键装到 iPhone：

### 第 1 步：云端免费生成 `FitForge-iOS.ipa`
1. 将本项目推送到你的 GitHub 仓库（公开仓库免费无限次使用 macOS Runner，私有仓库也有免费额度）。
2. 打开仓库顶部的 **Actions** → 等待 `Build FitForge (iOS IPA + Windows Desktop)` 跑完（约 4–6 分钟）。
3. 点进运行记录，在下方 **Artifacts** 直接下载 **`FitForge-iOS-IPA`**（解压得到 `FitForge-iOS.ipa`），同时还能下载 **`FitForge-Windows-Desktop`** 在 Windows 电脑直接双击运行。

### 第 2 步：在 Windows 上把 `.ipa` 装进 iPhone
1. 在 Windows 下载并安装免费工具 **[Sideloadly](https://sideloadly.io/)**（需同时装苹果官方非商店版 iTunes & iCloud，Sideloadly 官网有直接链接）。
2. 数据线连接 iPhone 到 Windows，解锁手机点击「信任此电脑」。
3. 打开 Sideloadly，把 `FitForge-iOS.ipa` 拖进去，输入你的个人 Apple ID → 点击 **Start**，约 30 秒即可看到桌面出现「**健迹**」App！
4. 首次打开前在 iPhone 上操作一次：
   - **设置 → 通用 → VPN 与设备管理** → 点你的 Apple ID → **信任**
   - **设置 → 隐私与安全性 → 开发者模式** → 开启并按提示重启一次

> 提示：免费个人 Apple ID 自签每 7 天需要续签一次（数据不会丢）。如果想彻底摆脱每周插电脑，可以用 **[SideStore](https://sidestore.io/)** 替代 Sideloadly，首次通过 Windows 装好后，以后在 iPhone 上连 Wi-Fi 即可自己一键续签！

---

## 如果有 Mac（Xcode 直接编译）

1. 在 Mac 上安装 **Xcode**（App Store 免费）与 **Flutter SDK**。
2. 在项目目录执行：
   ```bash
   flutter pub get
   open ios/Runner.xcworkspace
   ```
3. 在 Xcode 左侧选择 `Runner` → `Signing & Capabilities` → 选择你的 Apple ID (`Team`)，插上 iPhone，点击左上角 ▶ 运行（或在终端执行 `flutter run --release`）即可直接装入 iPhone 桌面独立运行！

## 跨平台运行命令

```bash
# 运行 iOS 模拟器 / 真机
flutter run

# 编译 Android 安装包
flutter build apk --release

# 运行 macOS / Windows 桌面端
flutter run -d macos
flutter run -d windows
```
