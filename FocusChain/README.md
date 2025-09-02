# FocusChain - 基于CTDP/RSIP的效率工具

一款面向大众的自制力增强效率App，通过数学/工程化的自控机制帮助用户降低启动成本，维持长期专注链条。

## 核心功能

### 1. 神圣座位模式 (CTDP原理)
- 链式时延协议：每次专注完成链条编号递增，中途放弃则清零
- 极简专注界面：时间进度条 + 链条编号显示
- 价值压缩反馈：实时提示放弃的代价

### 2. 下必为例判例机制
- 干扰处理弹窗：选择"放行"或"终止链条"
- 规则边界稳定：一次放行，同类行为永久允许

### 3. 线性时延启动
- 拖延破解：X分钟后自动提醒开始专注
- 未来偏好错觉：降低心理切换成本

### 4. 稳态容错恢复 (RSIP原理)
- 冷链机制：允许1次例外进入冷链
- 恢复条件：3天内完成2次专注即可恢复链条
- 防止心理崩塌：减少因偶发失败导致的彻底放弃

## 技术架构

- **开发语言**: Swift
- **UI框架**: SwiftUI + Combine
- **数据存储**: Core Data + iCloud同步
- **通知系统**: UserNotifications框架
- **最低版本**: iOS 15.0+

## 项目结构

```
FocusChain/
├── FocusChain/
│   ├── Models/              # 数据模型
│   │   ├── FocusSession.swift
│   │   ├── Chain.swift
│   │   ├── ExceptionRule.swift
│   │   └── ColdChain.swift
│   ├── Managers/           # 业务逻辑管理
│   │   ├── FocusManager.swift
│   │   └── ColdChainManager.swift
│   ├── Notifications/      # 通知管理
│   │   └── NotificationManager.swift
│   ├── Views/              # 界面组件
│   │   ├── FocusView.swift
│   │   ├── DelayStartView.swift
│   │   ├── StatsView.swift
│   │   └── SettingsView.swift
│   ├── FocusChainApp.swift # App入口
│   └── Persistence.swift   # Core Data配置
├── Package.swift
└── README.md
```

## 安装运行

1. 确保Xcode 13+ 和 iOS 15+ 环境
2. 打开终端，进入项目目录
3. 运行 `open Package.swift` 或在Xcode中打开项目
4. 选择目标设备并运行

## 设计理念

区别于传统番茄钟和习惯打卡应用，FocusChain基于:
- **CTDP (链式时延协议)**: 通过"一损俱损"机制增加持续约束力
- **RSIP (递归稳态迭代协议)**: 通过冷链恢复构建非线性心理杠杆
- **工程化自控**: 摒弃鸡汤励志，采用数理模型对抗拖延

## 合规性

- 数据本地优先存储
- 用户主动开启云端同步
- 支持数据导出和删除
- 符合GDPR和中国网络安全要求