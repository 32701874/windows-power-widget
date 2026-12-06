# Windows系统功率查看组件

![Windows系统功率查看组件](docs/banner.svg)

一个常驻桌面的 Windows 功率小组件：实时显示整机/CPU+GPU 功耗、历史曲线、kWh 与电费估算。本项目基于开源项目 **WattAWidget**（MIT，作者 Vinyas）修改，重点修复了旧版传感器库使用 WinRing0 内核驱动带来的 BYOVD 安全告警，并补全了 .NET Framework 运行依赖。

> 仓库说明：GitHub 仓库名只允许 ASCII 字符，因此仓库地址使用 `windows-power-widget`；中文项目名「Windows系统功率查看组件」用于 README、仓库描述与发布包说明。

## 功能

- **实时功率**：电池模式读取整机功率；交流电源模式读取 CPU 封装与独立显卡功率，并通过自校准的基础负载偏移逼近整机功耗。
- **历史曲线**：30 分钟常显迷你图，双击切换 24 小时 / 7 天视图；按分钟持久化到 CSV，保留 30 天。
- **电量与电费**：历史视图汇总 kWh，可按自定义电价折算成本地货币费用。
- **电池健康**：设计容量、当前满充容量与循环次数。
- **桌面组件行为**：不抢焦点、不出现在 Alt-Tab、位于壁纸之上而普通窗口之下，支持 Win+D 与虚拟桌面。
- **主题**：浅色/深色，默认跟随 Windows。

## 与上游版本的安全差异

- LibreHardwareMonitorLib 从 `0.9.4` 升级到 `0.9.6`，改用官方签名 **PawnIO** 驱动，不再内置带 BYOVD 风险的 `WinRing0` / `WattAWidget.sys`。火绒此前对该驱动的拦截问题随之消除。
- 补全 `System.Memory` 等 .NET Framework 依赖并嵌入单文件 exe，修复升级后重启不显示功率的问题。
- 新增启动诊断日志 `%LOCALAPPDATA%\WattAWidget\diag.log`，便于定位传感器初始化失败。
- 构建脚本自动从 nuget.org 拉取依赖并生成图标，仓库不提交二进制包与备份文件。

详见 [SECURITY.md](SECURITY.md) 与 [CHANGELOG.md](CHANGELOG.md)。

## 运行

1. 从 Releases 下载 `WattAWidget.exe`，放到任意目录直接运行；或按下方从源码构建。
2. 若交流电源下显示「no power sensors found」，请右键组件 → **Restart as administrator**，并按 [SECURITY.md](SECURITY.md) 安装官方签名 PawnIO 驱动。
3. 右键菜单可设置视图、主题、电价、开机自启、重置统计与退出。

| 操作 | 效果 |
|---|---|
| 拖动 | 移动组件 |
| 双击 |  Compact → 24 小时 → 7 天 视图循环 |
| 右键 | 视图、主题、电价、电池健康、重置/校准、自启、退出 |

## 从源码构建

需要 Windows 与 .NET Framework 4.8（系统自带 `csc.exe`，无需安装 .NET SDK）。

```powershell
powershell -ExecutionPolicy Bypass -File .\build.ps1
```

脚本会：

1. 从 nuget.org 下载 LibreHardwareMonitorLib `0.9.6`、HidSharp `2.1.0` 及所需 `System.*` 依赖；
2. 若 `src\app.ico` 不存在，自动调用 `tools\make-icon.ps1` 生成图标；
3. 将所有 DLL 以资源形式嵌入，产出单文件 `bin\WattAWidget.exe`。

CI 工作流 `.github/workflows/build.yml` 会在 push / PR 时执行同样的构建并上传产物。

## 数据位置

`%LOCALAPPDATA%\WattAWidget`：包含 `settings.ini`、按分钟的 `history\watt-YYYY-MM-DD.csv` 与 `diag.log`。删除该目录即可清除本地数据。

## 许可证与致谢

- 本项目代码：[MIT License](LICENSE)，保留上游作者 Vinyas 的版权声明。
- 第三方组件与许可：[THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md)。
- 上游项目：WattAWidget（Vinyas）；传感器库：LibreHardwareMonitor；驱动：PawnIO（namazso.eu，独立安装，不随仓库分发）。
