param(
    [Parameter(HelpMessage="要扫描的游戏安装目录（可选）")]
    [string]$GamePath
)

# 检查是否以管理员权限运行
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")
if (-not $isAdmin) {
    Write-Error "错误: 脚本需要以管理员权限运行才能添加防火墙规则"
    Write-Host "请右键点击脚本文件，选择 '以管理员身份运行'"
    Start-Sleep -Seconds 5
    exit 1
}

# 自动查找WeGame和AntiCheatExpert的安装目录
$scanDirectories = @()
$wegameFound = $false
$aceFound = $false

# 验证WeGame目录
function Test-WeGameDirectory {
    param([string]$Path)
    $requiredFiles = @("WeGame.exe", "wegameservice.exe", "TinyDL64.exe")
    foreach ($file in $requiredFiles) {
        if (-not (Test-Path -Path "$Path\$file" -PathType Leaf)) {
            return $false
        }
    }
    return $true
}

# 验证AntiCheatExpert目录
function Test-AntiCheatExpertDirectory {
    param([string]$Path)
    if (-not (Test-Path -Path "$Path\ACE-Tray.exe" -PathType Leaf)) {
        return $false
    }
    if (-not (Test-Path -Path "$Path\SGuard\x64\SGuard64.exe" -PathType Leaf)) {
        return $false
    }
    return $true
}

# 查找WeGame安装目录
$wegamePaths = @(
    "C:\Program Files (x86)\WeGame",
    "D:\Program Files (x86)\WeGame",
    "E:\Program Files (x86)\WeGame"
)

foreach ($path in $wegamePaths) {
    if (Test-Path -Path $path -PathType Container) {
        if (Test-WeGameDirectory -Path $path) {
            $scanDirectories += $path
            $wegameFound = $true
            Write-Host "找到WeGame目录: $path"
            break
        }
    }
}

# 查找AntiCheatExpert安装目录
$acePaths = @(
    "C:\Program Files (x86)\AntiCheatExpert",
    "C:\Program Files\AntiCheatExpert",
    "D:\Program Files (x86)\AntiCheatExpert",
    "D:\Program Files\AntiCheatExpert"
)

foreach ($path in $acePaths) {
    if (Test-Path -Path $path -PathType Container) {
        if (Test-AntiCheatExpertDirectory -Path $path) {
            $scanDirectories += $path
            $aceFound = $true
            Write-Host "找到AntiCheatExpert目录: $path"
            break
        }
    }
}

# 如果未找到WeGame，提示用户手动输入
if (-not $wegameFound) {
    Write-Host "未找到WeGame目录，需要手动指定"
    Write-Host "提示: 输入 'skip' 可跳过此环节"
    $wegameDir = Read-Host "请输入或粘贴WeGame安装目录路径"
    
    if ($wegameDir -eq "skip") {
        Write-Host "已跳过WeGame目录的添加"
    } elseif ($wegameDir -and (Test-Path -Path $wegameDir -PathType Container)) {
        if (Test-WeGameDirectory -Path $wegameDir) {
            $scanDirectories += $wegameDir
            Write-Host "已添加WeGame目录: $wegameDir"
        } else {
            Write-Host "警告: 输入的路径不是有效的WeGame目录（缺少必要文件）"
        }
    } else {
        Write-Host "警告: 输入的路径不存在或不是目录"
    }
}

# 如果未找到AntiCheatExpert，提示用户手动输入
if (-not $aceFound) {
    Write-Host "未找到AntiCheatExpert目录，需要手动指定"
    Write-Host "提示: 输入 'skip' 可跳过此环节"
    $aceDir = Read-Host "请输入或粘贴AntiCheatExpert安装目录路径"
    
    if ($aceDir -eq "skip") {
        Write-Host "已跳过AntiCheatExpert目录的添加"
    } elseif ($aceDir -and (Test-Path -Path $aceDir -PathType Container)) {
        if (Test-AntiCheatExpertDirectory -Path $aceDir) {
            $scanDirectories += $aceDir
            Write-Host "已添加AntiCheatExpert目录: $aceDir"
        } else {
            Write-Host "警告: 输入的路径不是有效的AntiCheatExpert目录（缺少必要文件）"
        }
    } else {
        Write-Host "警告: 输入的路径不存在或不是目录"
    }
}

# 自动查找游戏目录
$gameDirsFound = @()
$gamePaths = @(
    "C:\WeGameApps",
    "D:\WeGameApps",
    "E:\WeGameApps"
)

foreach ($path in $gamePaths) {
    if (Test-Path -Path "$path\rail_apps" -PathType Container) {
        $gameDirsFound += "$path\rail_apps"
        Write-Host "找到游戏目录: $path\rail_apps"
    }
}

# 如果找到游戏目录，自动添加
foreach ($gameDir in $gameDirsFound) {
    $scanDirectories += $gameDir
}

# 如果未找到游戏目录，提示用户手动输入
if ($gameDirsFound.Count -eq 0) {
    Write-Host "未找到游戏目录，需要手动指定"
    Write-Host "提示: 输入 'skip' 可跳过此环节"
    $userGameDir = Read-Host "请输入或粘贴游戏安装目录路径"
    
    if ($userGameDir -eq "skip") {
        Write-Host "已跳过游戏目录的添加"
    } elseif ($userGameDir -and (Test-Path -Path $userGameDir -PathType Container)) {
        $scanDirectories += $userGameDir
        Write-Host "已添加游戏安装目录: $userGameDir"
    } else {
        Write-Host "警告: 输入的路径不存在或不是目录，将跳过添加"
    }
}

# 保留命令行参数方式（向后兼容）
if ($GamePath -and (Test-Path -Path $GamePath -PathType Container)) {
    $scanDirectories += $GamePath
    Write-Host "已通过命令行参数添加游戏目录: $GamePath"
}

# 检查是否找到任何目录
if ($scanDirectories.Count -eq 0) {
    Write-Error "未找到WeGame或AntiCheatExpert的安装目录，请手动指定游戏安装目录"
    Start-Sleep -Seconds 5
    exit 1
}

Write-Host "找到以下目录进行扫描:"
foreach ($dir in $scanDirectories) {
    Write-Host "- $dir"
}
Write-Host "=" * 80

# 扫描所有目录中的exe文件
$exeFiles = @()
foreach ($dir in $scanDirectories) {
    Write-Host "正在扫描目录: $dir"
    Write-Host "寻找所有.exe文件..."
    
    $dirExeFiles = Get-ChildItem -Path $dir -Filter "*.exe" -Recurse -ErrorAction SilentlyContinue
    $exeFiles += $dirExeFiles
    
    Write-Host "在该目录找到 $($dirExeFiles.Count) 个.exe文件"
    Write-Host "-" * 80
}

if ($exeFiles.Count -eq 0) {
    Write-Host "未找到任何.exe文件"
    exit 0
}

Write-Host "找到 $($exeFiles.Count) 个.exe文件"
Write-Host "=" * 80

# 遍历每个exe文件并添加防火墙规则
$successCount = 0
$failedCount = 0
$skippedCount = 0

foreach ($exeFile in $exeFiles) {
    $exePath = $exeFile.FullName
    $ruleName = "Allow $($exeFile.Name)"
    
    Write-Host "处理: $($exeFile.Name)"
    Write-Host "路径: $exePath"
    
    # 检查规则是否已存在
    $checkCommand = "netsh advfirewall firewall show rule name=`"$ruleName`""
    $checkResult = Invoke-Expression -Command $checkCommand 2>&1
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "⚠ 防火墙规则已存在，跳过添加"
        $skippedCount++
    } else {
        # 构建netsh命令
        $netshCommand = "netsh advfirewall firewall add rule name=`"$ruleName`" dir=in action=allow program=`"$exePath`" profile=public,private"
        
        try {
            # 执行命令
            $result = Invoke-Expression -Command $netshCommand 2>&1
            
            # 检查执行结果
            if ($LASTEXITCODE -eq 0) {
                Write-Host "✓ 成功添加防火墙规则"
                $successCount++
            } else {
                Write-Host "✗ 添加防火墙规则失败: $result"
                $failedCount++
            }
        } catch {
            Write-Host "✗ 执行命令时出错: $($_.Exception.Message)"
            $failedCount++
        }
    }
    
    Write-Host "-" * 80
}

Write-Host "=" * 80
Write-Host "扫描和防火墙规则添加完成"
Write-Host "共处理 $($exeFiles.Count) 个.exe文件"
Write-Host "成功: $successCount"
Write-Host "失败: $failedCount"
Write-Host "跳过: $skippedCount"

if ($failedCount -gt 0) {
    Write-Host "注意: 部分防火墙规则添加失败，请检查权限和路径是否正确"
}

if ($skippedCount -gt 0) {
    Write-Host "注意: $skippedCount 个防火墙规则已存在，已跳过添加"
}

Write-Host ""
Write-Host "按任意键退出..."
$null = $Host.UI.RawUI.ReadKey('NoEcho,IncludeKeyDown')
