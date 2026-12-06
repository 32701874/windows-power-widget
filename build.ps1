# Builds WattAWidget.exe using the built-in .NET Framework C# compiler (no SDK needed).
# Security fix: LibreHardwareMonitorLib 0.9.6 (PawnIO) replaces the vulnerable WinRing0 build.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$pkgDir = Join-Path $root 'packages'
$bin = Join-Path $root 'bin'
New-Item -ItemType Directory -Force $pkgDir | Out-Null
New-Item -ItemType Directory -Force $bin | Out-Null

# Binary icon assets are intentionally not checked in; generate from source when missing.
$ico = Join-Path $root 'src\app.ico'
if (-not (Test-Path $ico)) {
    Write-Host 'src\app.ico not found; generating from tools\make-icon.ps1...'
    & (Join-Path $root 'tools\make-icon.ps1')
    if (-not (Test-Path $ico)) { throw 'Icon generation failed' }
}

function Get-Pkg([string]$id, [string]$ver) {
    $dir = Join-Path $pkgDir "$id.$ver"
    if (-not (Test-Path $dir)) {
        $zip = Join-Path $pkgDir "$id.$ver.zip"
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        Write-Host "Downloading $id $ver from nuget.org..."
        Invoke-WebRequest -Uri "https://api.nuget.org/v3-flatcontainer/$id/$ver/$id.$ver.nupkg" -OutFile $zip -UseBasicParsing
        Expand-Archive -Path $zip -DestinationPath $dir
        Remove-Item $zip
    }
    return $dir
}

function Find-Lib([string]$pkgRoot, [string]$dllName, [string[]]$tfms) {
    # LHM 0.9.5+ ships DLLs under runtimes/win-x64/lib/ and ref/ (no plain lib/).
    # Old versions used lib\. Try both layouts, preferring net472.
    $candidates = @()
    foreach ($tfm in $tfms) {
        $candidates += (Join-Path $pkgRoot "lib\$tfm\$dllName")
        $candidates += (Join-Path $pkgRoot "runtimes\win-x64\lib\$tfm\$dllName")
        $candidates += (Join-Path $pkgRoot "ref\$tfm\$dllName")
    }
    foreach ($p in $candidates) {
        if (Test-Path $p) { return $p }
    }
    throw "$dllName not found in $pkgRoot (tried: $($candidates -join ', '))"
}

# 0.9.6 = PawnIO-based build (no vulnerable WinRing0 driver). Fixes BYOVD flagging.
$lhmRoot = Get-Pkg 'librehardwaremonitorlib' '0.9.6'
$hidRoot = Get-Pkg 'hidsharp' '2.1.0'
$lhmDll = Find-Lib $lhmRoot 'LibreHardwareMonitorLib.dll' @('net472','net47','netstandard2.0')
$hidDll = Find-Lib $hidRoot 'HidSharp.dll' @('net472','net47','net35','netstandard2.0')
Write-Host "Using LHM: $lhmDll"
Write-Host "Using HidSharp: $hidDll"

# Stop a running instance so the exe can be replaced; wait for file handles to release
$proc = @(Get-Process WattAWidget -ErrorAction SilentlyContinue) + @(Get-Process WattWidget -ErrorAction SilentlyContinue)
if ($proc) {
    $proc | Stop-Process -Force
    foreach ($p in $proc) { try { $p.WaitForExit(5000) } catch {} }
    Start-Sleep -Milliseconds 500
}

# LHM 0.9.6 depends on System.Memory and friends under .NET Framework.
# Download the small net461/net46 assemblies and embed them into the exe.
$extraDeps = @(
    @{ Id='system.memory'; Ver='4.5.5'; Rel='lib\net461\System.Memory.dll' },
    @{ Id='system.buffers'; Ver='4.5.1'; Rel='lib\net461\System.Buffers.dll' },
    @{ Id='system.numerics.vectors'; Ver='4.5.0'; Rel='lib\net46\System.Numerics.Vectors.dll' },
    @{ Id='system.runtime.compilerservices.unsafe'; Ver='4.5.3'; Rel='lib\net461\System.Runtime.CompilerServices.Unsafe.dll' },
    @{ Id='system.threading.tasks.extensions'; Ver='4.5.4'; Rel='lib\net461\System.Threading.Tasks.Extensions.dll' },
    @{ Id='system.valuetuple'; Ver='4.5.0'; Rel='lib\net461\System.ValueTuple.dll' }
)
$extraDlls = @()
foreach ($d in $extraDeps) {
    $depRoot = Get-Pkg $d.Id $d.Ver
    $dll = Join-Path $depRoot $d.Rel
    if (-not (Test-Path $dll)) { throw "Missing dependency DLL: $dll" }
    $extraDlls += $dll
    Write-Host "Using dep: $($d.Id) -> $dll"
}

$refs = @(
    '/r:System.dll', '/r:System.Core.dll', '/r:System.Drawing.dll',
    '/r:System.Windows.Forms.dll', '/r:System.Management.dll', '/r:Microsoft.CSharp.dll',
    '/r:Microsoft.VisualBasic.dll',
    "/r:$lhmDll",
    "/res:$lhmDll,LibreHardwareMonitorLib.dll",
    "/res:$hidDll,HidSharp.dll"
)
foreach ($dll in $extraDlls) {
    $refs += "/r:$dll"
    $refs += "/res:$dll,$([IO.Path]::GetFileName($dll))"
}

# If the LHM build is netstandard2.0, csc needs the netstandard facade reference
if ($lhmDll -match 'netstandard2\.0') {
    $facades = @(
        "${env:ProgramFiles(x86)}\Reference Assemblies\Microsoft\Framework\.NETFramework\v4.8\Facades\netstandard.dll",
        "${env:ProgramFiles(x86)}\Reference Assemblies\Microsoft\Framework\.NETFramework\v4.7.2\Facades\netstandard.dll",
        "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\Facades\netstandard.dll"
    ) | Where-Object { Test-Path $_ } | Select-Object -First 1
    if (-not $facades) {
        $gac = Get-ChildItem "$env:WINDIR\Microsoft.NET\assembly\GAC_MSIL\netstandard" -Recurse -Filter netstandard.dll -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($gac) { $facades = $gac.FullName }
    }
    if (-not $facades) { throw "netstandard.dll facade not found" }
    $refs += "/r:$facades"
}

$csc = "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
& $csc /nologo /target:winexe /optimize+ `
    /win32manifest:"$root\src\app.manifest" `
    /win32icon:"$ico" `
    /out:"$bin\WattAWidget.exe" `
    @refs `
    "$root\src\WattWidget.cs"
if ($LASTEXITCODE -ne 0) { throw "Compilation failed ($LASTEXITCODE)" }
# DLLs are embedded in the exe now; remove leftovers from older builds
Remove-Item (Join-Path $bin 'LibreHardwareMonitorLib.dll'), (Join-Path $bin 'HidSharp.dll') -ErrorAction SilentlyContinue
# standalone ico beside the exe (shortcuts reference it to dodge stale icon caches)
Copy-Item $ico (Join-Path $bin 'WattAWidget.ico') -Force
Write-Host "Built: $bin\WattAWidget.exe (single file)"
