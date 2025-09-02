# FocusChain - 基于CTDP/RSIP的专注效率工具

## 项目简介

FocusChain 是一款基于 CTDP（链式时延协议）和 RSIP（递归稳态迭代协议）的iOS专注效率应用。通过数学化的自控机制和心理学原理，帮助用户建立长期专注习惯，解决拖延、半途放弃和三分钟热度问题。

## 核心特性

### 🔗 神圣座位模式（CTDP原理）
- **一损俱损链条**：每次专注完成，链条编号递增，一旦中途放弃，链条清零
- **价值压缩反馈**：根据链条长度计算累计价值，强化放弃成本
- **压力等级系统**：链条越长，心理压力越大，增强坚持动力

### ⚖️ 下必为例判例机制
- **智能判例系统**：遇到干扰时，用户需决策是否放行或终止
- **永久规则生效**：一旦创建例外规则，未来同类干扰将自动按规则处理
- **避免侥幸心理**：防止"下不为例"的自我欺骗

### ❄️ 冷链恢复机制（RSIP协议）
- **稳态容错设计**：链条断裂后进入3天冷链恢复期
- **恢复条件明确**：需在期限内完成2次成功专注
- **避免彻底放弃**：减少因偶发失败导致的心理崩塌

### ⏰ 线性时延启动
- **承诺式延迟**：设置延迟启动时间，利用未来偏好错觉
- **心理准备机制**：给用户缓冲时间，降低启动阻力
- **倒计时提醒**：到时自动提醒，减少拖延

### 📊 数据统计与成就系统
- **专注指数**：综合完成率、时长、一致性的量化评分
- **成就徽章**：多维度成就系统，包含链条、时间、坚持等类别
- **趋势分析**：可视化展示专注数据和进步轨迹

## 技术架构

### 前端技术栈
- **SwiftUI**：现代化声明式UI框架
- **Combine**：响应式编程，状态管理
- **Charts**：数据可视化图表
- **Core Data**：本地数据持久化

### 核心设计模式
- **MVVM架构**：清晰的视图-数据分离
- **Manager模式**：功能模块化管理
- **Observer模式**：状态变化响应

### 数据模型
```
FocusSession (专注会话)
├── Chain (链条状态)
├── ColdChain (冷链记录)
├── ExceptionRule (例外规则)
├── DelayedStart (延迟启动)
└── Achievement (成就系统)
```

## 项目结构

```
FocusChain/
├── Models/                 # 数据模型
│   ├── FocusSession.swift
│   ├── Chain.swift
│   ├── ColdChain.swift
│   ├── ExceptionRule.swift
│   ├── DelayedStart.swift
│   └── Achievement.swift
├── Views/                  # UI界面
│   ├── FocusView.swift
│   ├── SacredChainView.swift
│   ├── ExceptionDecisionView.swift
│   ├── DelayStartView.swift
│   └── StatsView.swift
├── Managers/               # 业务逻辑
│   ├── FocusManager.swift
│   ├── ColdChainManager.swift
│   ├── DelayedStartManager.swift
│   └── StatsManager.swift
├── Notifications/          # 通知管理
│   └── NotificationManager.swift
└── Tests/                  # 单元测试
    └── FocusChainTests.swift
```

## 核心算法

### CTDP压力计算
```swift
enum ChainPressureLevel {
    case none     // 0链
    case low      // 1-3链
    case medium   // 4-9链  
    case high     // 10-29链
    case critical // 30+链
}

价值 = 链条长度 × 压力倍数
```

### 专注指数计算
```swift
专注指数 = (完成率 × 0.4 + 时长得分 × 0.3 + 一致性得分 × 0.3) × 100
```

### 冷链恢复条件
```swift
恢复条件：3天内完成2次25分钟专注
过期处理：超时后冷链记录标记为过期
```

## 安装与运行

### 环境要求
- iOS 16.0+
- Xcode 14.0+
- Swift 5.7+

### 安装步骤
1. 克隆仓库：`git clone https://github.com/username/focus-chain.git`
2. 打开 `FocusChain.xcodeproj`
3. 选择目标设备
4. 运行项目

### 权限配置
应用需要以下权限：
- **通知权限**：用于专注提醒和冷链通知
- **背景运行**：保持倒计时功能

## 使用指南

### 基本流程
1. **开启专注**：点击"开启神圣专注"按钮
2. **遇到干扰**：点击"遇到干扰"按钮，进行判例决策
3. **完成专注**：倒计时结束自动完成，链条+1
4. **查看统计**：在"数据中心"查看进度和成就

### 延迟启动
1. 选择"延迟启动"
2. 设置延迟时间（5-60分钟）
3. 确认承诺后等待通知

### 冷链恢复
1. 链条断裂后自动进入冷链
2. 收到恢复提醒通知
3. 在3天内完成2次专注恢复链条

## 测试

运行单元测试：
```bash
xcodebuild test -scheme FocusChain -destination 'platform=iOS Simulator,name=iPhone 14'
```

测试覆盖：
- ✅ CTDP链式协议
- ✅ 判例机制
- ✅ 冷链恢复
- ✅ 统计系统
- ✅ 成就解锁

## 贡献指南

1. Fork项目
2. 创建特性分支：`git checkout -b feature/amazing-feature`
3. 提交更改：`git commit -m 'Add amazing feature'`
4. 推送分支：`git push origin feature/amazing-feature`
5. 提交Pull Request

## 许可证

本项目采用 MIT 许可证 - 查看 [LICENSE](LICENSE) 文件了解详情

## 联系方式

- 项目地址：https://github.com/username/focus-chain
- 问题反馈：https://github.com/username/focus-chain/issues

---

**FocusChain** - 让专注成为一种信仰 🔗