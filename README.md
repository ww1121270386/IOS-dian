# 电耗管家 · iOS 版

电动汽车电耗记录助手：记录充电、电耗趋势、费用与持有成本、保养提醒，同时记录新能源车的年限与里程。

- **iOS 源码**：本仓库（根目录即 Xcode 工程，`project.yml` + XcodeGen）
- **鸿蒙源码**：https://github.com/ww1121270386/harmony-dian

## 构建

```bash
brew install xcodegen
xcodegen generate
open FuelMate.xcodeproj
```

CI 会在每次推送时自动构建未签名 ipa，并发布到 Releases（`ios-v<版本>-<build>`）。

## 说明

本软件的设计、编码与部署全部由 AI 完成，感谢《WorkBuddy》《DeepSeek》。



> 仓库已重构为 iOS 单一工程，CI 路径同步为 `FuelMate/**`。
