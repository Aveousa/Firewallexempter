# 以管理员权限运行
if (-not ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Error "错误: 脚本需要以管理员权限运行"
    Start-Sleep -Seconds 5
    exit 1
}

Write-Host "正在删除通过FirewallExeScanner生成的防火墙规则..."
Write-Host "=" * 60

# 获取所有防火墙规则
$rules = netsh advfirewall firewall show rule name=all | Select-String "Rule Name:"

# 遍历并删除符合条件的规则
$deletedCount = 0
foreach ($rule in $rules) {
    $ruleName = $rule.ToString().Replace("Rule Name:", "").Trim()
    if ($ruleName -like "Allow *.exe") {
        Write-Host "删除规则: $ruleName"
        netsh advfirewall firewall delete rule name="$ruleName"
        $deletedCount++
    }
}

Write-Host "=" * 60
Write-Host "规则删除完成！"
Write-Host "共删除 $deletedCount 个规则"
Write-Host ""
Write-Host "按任意键退出..."
$null = $Host.UI.RawUI.ReadKey('NoEcho,IncludeKeyDown')
