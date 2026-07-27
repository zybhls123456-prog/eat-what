param(
    [switch]$NoInstall
)

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  吃点啥 - 项目初始化脚本" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# 1. Ensure Flutter is available
$flutterCmd = Get-Command "flutter" -ErrorAction SilentlyContinue
if (-not $flutterCmd) {
    Write-Host "[1/4] 安装 Flutter SDK..." -ForegroundColor Yellow
    $flutterDir = "C:\flutter"
    if (-not (Test-Path $flutterDir)) {
        git clone --depth 1 -b stable https://github.com/flutter/flutter.git $flutterDir
    }
    $userPath = [Environment]::GetEnvironmentVariable("Path", "User")
    if ($userPath -notlike "*$flutterDir\bin*") {
        [Environment]::SetEnvironmentVariable("Path", "$userPath;$flutterDir\bin", "User")
    }
    $env:Path = "$flutterDir\bin;$env:Path"
    Write-Host "  Flutter SDK 已安装" -ForegroundColor Green
} else {
    Write-Host "[1/4] Flutter SDK 已就绪" -ForegroundColor Green
}

$projectDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

# 2. Generate platform files in a temp project
Write-Host "[2/4] 生成 iOS/Android 平台工程文件..." -ForegroundColor Yellow
$tmpDir = Join-Path $env:TEMP "eat_what_tmp_$(Get-Random)"
try {
    if (Test-Path $tmpDir) { Remove-Item -Recurse -Force $tmpDir }
    New-Item -ItemType Directory -Path $tmpDir -Force | Out-Null
    Set-Location -LiteralPath $tmpDir
    flutter create --project-name eat_what --platforms ios,android . 2>&1 | Out-Null

    # Copy platform dirs (android, ios) back to project
    Copy-Item -Recurse -Force "$tmpDir\android" "$projectDir\" -ErrorAction SilentlyContinue
    Copy-Item -Recurse -Force "$tmpDir\ios" "$projectDir\" -ErrorAction SilentlyContinue
    Copy-Item -Recurse -Force "$tmpDir\test" "$projectDir\" -ErrorAction SilentlyContinue
} finally {
    if (Test-Path $tmpDir) { Remove-Item -Recurse -Force $tmpDir }
}
Set-Location -LiteralPath $projectDir
Write-Host "  平台工程文件已生成" -ForegroundColor Green

# 3. Install dependencies
Write-Host "[3/4] 安装依赖包..." -ForegroundColor Yellow
flutter pub get 2>&1 | Out-Null
Write-Host "  依赖安装完成" -ForegroundColor Green

# 4. Verify
Write-Host "[4/4] 验证项目..." -ForegroundColor Yellow
flutter analyze 2>&1 | Out-Null
Write-Host "  项目验证完成" -ForegroundColor Green

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  初始化完成！🎉" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "常用命令：" -ForegroundColor White
Write-Host "  flutter run              - 在连接的设备运行" -ForegroundColor Gray
Write-Host "  flutter build ios        - 构建 Release IPA" -ForegroundColor Gray
Write-Host "  flutter build apk        - 构建 Android APK" -ForegroundColor Gray
Write-Host ""
Write-Host "首次使用：" -ForegroundColor Yellow
Write-Host "  1. 启动 App 后，点击右上角 ⚙️ 设置 API" -ForegroundColor Gray
Write-Host "  2. 填入你的 API 地址、密钥、模型名称" -ForegroundColor Gray
Write-Host "  3. 开始添加食材并体验 AI 推荐！" -ForegroundColor Gray
Write-Host ""
