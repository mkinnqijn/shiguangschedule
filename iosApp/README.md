# 课程表 iOS

`iosApp` 是 `personal-android` 的 SwiftUI 外壳，课程页面、作息解析、数据迁移、导入导出和设置使用共享 Compose 与 Kotlin。应用名为「课程表」。App 和 Widget Extension 共用 `Configuration/Config.xcconfig` 中的 iOS 16.0 目标。iPhone 系统版本低于 16.0 时无法安装。

## 构建

在 GitHub Actions 运行 `iOS port validation`。顺序为 Swift 快照测试、真机 arm64 构建和打包、iOS Simulator 构建、Kotlin Simulator 测试、简体中文 Simulator 启动检查和 Android 回归。真机 CI 使用 Debug 配置，适用于个人侧载验证。Runner 使用 macOS arm64、Xcode 26.4.1、JDK 21 和仓库的 Gradle Wrapper 9.7.1。Kotlin 2.4.0 和 AGP 9.3.1 来自个人分支。[Kotlin 兼容性表](https://kotlinlang.org/docs/multiplatform/multiplatform-compatibility-guide.html)

CI 在 `ios-device-builds` 中发布 IPA，在 `ios-simulator-builds` 中发布 Simulator ZIP 和截图。

| 文件 | 用途 |
|---|---|
| `schedule-iphonesimulator.zip` | Simulator 主应用与 WidgetKit 扩展 |
| `simulator-launch-zh-Hans.png` | 简体中文课表页的 Simulator 启动截图 |
| `schedule-full-unsigned.ipa` | 主应用与 WidgetKit 扩展。部署时需要为两个 Bundle ID 签名，两个描述文件需授权同一 App Group |
| `schedule-sideloadly-free-unsigned.ipa` | 免费侧载主应用包，包含数据迁移、课表、日历与本地通知。该包没有主屏幕小组件 |

`ios-build-and-test-reports` 收集 Xcode 构建和 iOS 测试报告。Android 回归结果在 `android-regression-test-reports`。

## Windows 免费侧载

1. 从生成该提交的 Actions 运行下载 `ios-device-builds`，解压后用 Sideloadly 打开 `schedule-sideloadly-free-unsigned.ipa`。
2. 通过 USB 连接 iPhone 并信任电脑。在 Sideloadly 选择 iPhone，用自己的免费 Apple ID 本地签名，启用自动续签。iOS 16 或更高版本需启用「设置 → 隐私与安全性 → 开发者模式」。如 iPhone 提示信任开发者，在「设置 → 通用 → VPN 与设备管理」完成信任。
3. 首次用 USB 配对后可使用 Wi-Fi 续签。让 Windows 上的 Sideloadly Daemon 在有效期内通过 USB 或同一局域网发现设备。后续更新保持同一个 Apple ID 和最终 Bundle ID，避免 iPhone 把更新识别为另一个应用。免费描述文件的有效期为 7 天。[Sideloadly 官方 FAQ](https://sideloadly.io/faq) · [Apple 个人团队说明](https://developer.apple.com/help/account/basics/about-your-developer-account/)

Apple 当前的 iOS 能力表列出免费开发者可用 App Groups。WidgetKit 的实际共享还取决于侧载工具能否同时为 App 和扩展配置并保留同一组 entitlement。Sideloadly 官方更新记录将自定义 entitlement 功能列为 Apple Developer Program 专用，完整包在免费 Apple ID 和 Windows 组合下需要实机确认。主应用包为这个限制提供免费路径。[Apple iOS 能力表](https://developer.apple.com/help/account/reference/supported-capabilities-ios/) · [Sideloadly 更新记录](https://sideloadly.io/changelog.html)

具备对应签名配置时，可用 Xcode 的 `iosApp` scheme 为 App 和 Widget 两个 Target 分别签名，并在两个 App ID 下注册 `group.com.mkinnqijn.shiguangschedule`。若 Bundle ID 已被占用，在本地 Xcode 设置传入 `SCHEDULE_APP_IDENTIFIER` 并在签名团队注册由其派生的 App Group。每个 Target 的 `DEVELOPMENT_TEAM` 由签名人在本地指定。

## 从 Android 迁移

在 Android 的备份页面导出完整备份，将文件通过「文件」或 WebDAV 放到 iPhone 上，再在 iOS 备份页导入。课程 JSON 供单张课表导入。课程简称和作息绑定按共享导入规则处理。两台设备的数据库各自保存。现有完整备份会迁移课表数据、样式和壁纸，提醒与跳过日期需要在新设备重新配置。WebDAV 凭据存在设备 Keychain 中，换设备时需要重新填写。

## 平台行为与验收

- 课程提醒由用户开启时请求系统授权。iOS 维护最多 64 条待处理通知的课程提醒队列，并为其他通知保留已占用名额。重新打开 App、课表和假期变动、系统时间变化时会重新计算。长期不打开 App 时，系统不会保证补充队列。
- Widget 从共享容器读取快照，课程、配色和周期随同步更新。快照覆盖未来 35 天，App 活跃及系统日期变化时续写。WidgetKit 控制实际刷新的时点。[WidgetKit 刷新说明](https://developer.apple.com/documentation/widgetkit/keeping-a-widget-up-to-date/)
- 勿扰与静音控制、Android 常驻通知、精确闹钟权限和穿戴设备兼容同步属于 Android 专属行为。iOS 通知设置提供课程提醒和提前时间，假期页面继续提供官方更新及手动日期编辑。
- WebDAV 访问本地服务器时由系统处理局域网授权。教务浏览器使用 WKWebView，保持 ATS。学校若仅提供普通 HTTP，则需要按实际域名核对并配置例外。iOS 更新通过新侧载包完成。
- iPhone 验收需覆盖安装、续签、真实课程备份恢复、提醒授权与触发、日历、常用教务站点、WebDAV、主题和语言。Widget 接入需用实际描述文件检查 App Group 和桌面显示。
