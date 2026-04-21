@echo off

:: 以管理员权限运行
:: 删除通过FirewallExeScanner.ps1生成的防火墙规则

echo 正在删除通过FirewallExeScanner生成的防火墙规则...
echo ================================================

:: 直接删除所有以"Allow "开头且包含".exe"的规则
for /f "usebackq tokens=*" %%r in (`netsh advfirewall firewall show rule name=all ^| findstr "Rule Name:" ^| findstr "Allow.*\.exe"`) do (
    set "rule=%%r"
    setlocal enabledelayedexpansion
    set "ruleName=!rule:Rule Name:=!"
    set "ruleName=!ruleName:~1!"
    echo 删除规则: !ruleName!
    netsh advfirewall firewall delete rule name="!ruleName!"
    endlocal
)

echo ================================================
echo 规则删除完成！
echo 
echo 按任意键退出...
pause >nul
