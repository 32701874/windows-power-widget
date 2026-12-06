# 第三方声明

本项目在构建时从 nuget.org 获取下列依赖，并将其以未修改的程序集资源形式嵌入 `WattAWidget.exe`。仓库本身不提交 DLL 二进制文件。

## LibreHardwareMonitorLib

- 版本：`0.9.6`
- 来源：https://github.com/LibreHardwareMonitor/LibreHardwareMonitor
- 许可：Mozilla Public License 2.0（MPL-2.0）
- 许可文本：https://www.mozilla.org/en-US/MPL/2.0/
- 用途：读取 CPU 封装与 GPU 功率传感器。本版本使用 PawnIO 驱动，不再包含 WinRing0。

## HidSharp

- 版本：`2.1.0`
- 来源：https://github.com/IntergatedCircuits/HidSharp （原作者 James F. Bellinger）
- 许可：Apache License 2.0
- 许可文本：https://www.apache.org/licenses/LICENSE-2.0
- 用途：LibreHardwareMonitorLib 的 HID 依赖，未修改。

## .NET Framework 支持库

以下程序集用于满足 LibreHardwareMonitorLib 0.9.6 在 .NET Framework 下的运行依赖，均来自 NuGet 官方包，未修改：

| 包 | 版本 | 许可 |
|---|---|---|
| System.Memory | 4.5.5 | MIT |
| System.Buffers | 4.5.1 | MIT |
| System.Numerics.Vectors | 4.5.0 | MIT |
| System.Runtime.CompilerServices.Unsafe | 4.5.3 | MIT |
| System.Threading.Tasks.Extensions | 4.5.4 | MIT |
| System.ValueTuple | 4.5.0 | MIT |

## PawnIO

- 签发者：`namazso.eu`
- 许可与来源：请以 PawnIO 官方发布为准。
- 说明：PawnIO 驱动由用户单独安装，本项目不分发、不嵌入其安装包或驱动文件。
