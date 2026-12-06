# 安全说明

## WinRing0 / BYOVD 问题

旧版 WattAWidget 使用 LibreHardwareMonitorLib 0.9.4，附带 `WattAWidget.sys`（WinRing0 内核驱动）。火绒等安全软件会将其标记为 BYOVD（Bring Your Own Vulnerable Driver）风险并阻止启动。

本项目的处理方式不是给旧驱动加白名单，而是从依赖层面移除风险：

- 将 LibreHardwareMonitorLib 升级到 `0.9.6`，使用其 PawnIO 分支；
- 不再打包 `WinRing0` / `WattAWidget.sys`；
- 使用官方签名、签发者为 `namazso.eu` 的 PawnIO 驱动。

## 安装 PawnIO

1. 从 PawnIO 官方渠道获取签名安装包（签发者 `namazso.eu`），不要使用来源不明的驱动文件。
2. 以管理员身份执行静默安装：

   ```powershell
   PawnIO_setup.exe -install -silent
   ```

3. 验证：构建产物中应包含 PawnIO 引用、不再包含 WinRing0；启动后 `%LOCALAPPDATA%\WattAWidget\diag.log` 应出现类似 `Init OK, hardware count=2` 的记录，且 `history\watt-YYYY-MM-DD.csv` 持续写入功率数值。

## 明确不要做的事

- 不要把旧版 `WattAWidget.sys` 放回安装目录。
- 不要为了让旧 exe 运行而给火绒添加白名单。
- 不要从第三方镜像下载驱动；只使用官方签名安装包。

## 报告问题

如发现驱动被安全软件拦截，请附上安全软件名称、拦截时间、`diag.log` 内容，以及构建时输出使用的 LibreHardwareMonitorLib 版本。
