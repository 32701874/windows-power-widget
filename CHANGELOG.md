# 更新日志

## 本地安全修复（2026-12-06，未计入上游版本号）

- 将 LibreHardwareMonitorLib 从 `0.9.4` 升级到 `0.9.6`，改用官方签名 PawnIO 驱动，移除 `WinRing0` / `WattAWidget.sys` 带来的 BYOVD 安全告警。
- 补全 `System.Memory`、`System.Buffers`、`System.Numerics.Vectors`、`System.Runtime.CompilerServices.Unsafe`、`System.Threading.Tasks.Extensions`、`System.ValueTuple` 等 .NET Framework 依赖并嵌入单文件 exe，修复重启后功率为空的问题。
- 增加启动诊断日志 `%LOCALAPPDATA%\WattAWidget\diag.log`，移除周期性读取日志刷屏。
- 构建脚本支持在缺少 `src\app.ico` 时自动生成图标，仓库不再提交二进制资源。
- 更新中文文档、安全说明与第三方声明，适配 GitHub 仓库规范。

## 1.0.0 — 2026-07-30

上游初始版本。

- 桌面置顶功率组件：电池模式读取整机功率，交流模式读取 CPU+GPU 传感器并通过自校准偏移估算整机功耗
- 充电时估算墙上功耗，副行显示 CPU/GPU 拆分
- 30 分钟迷你图，双击切换 24 小时 / 7 天历史视图
- 按电源类型着色的小时柱状图
- kWh 汇总与按电价计算的费用估算
- 浅色/深色主题，默认跟随 Windows
- 电池健康对话框（设计容量、当前满充容量、循环次数）
- 支持 Win+D 与虚拟桌面，位于壁纸之上、普通窗口之下
- 单文件 exe，历史数据以分钟级 CSV 保存在 `%LOCALAPPDATA%\WattAWidget`
