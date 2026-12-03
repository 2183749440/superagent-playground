# 启动 dsh-superagent 面板（Windows / PowerShell 7）
# 用法：先把下面三个路径改成你机器上的真实位置，再双击或运行它。
# 行为：端口已经在听 -> 取最近日志里的 token 直接打开面板；
#       没在听         -> 先把服务拉起来，等端口通了再打开。

$DshHome     = 'D:\DeepSeek Harness'   # DSH 安装目录
$ProfileName = 'superagent'            # profile 名字
$LogDir      = 'D:\dsh-notes'          # 日志目录（token 从这里的日志里取）
$Port        = 3082

$nodeBin = Join-Path $DshHome 'resources\runtime\primary-runtime\dependencies\node\bin'
$dshCmd  = Join-Path $DshHome 'resources\runtime\cli\bin\dsh.cmd'

function Test-PanelListening {
    $c = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue
    return [bool]$c
}

function Get-PanelUrl {
    $files = Get-ChildItem $LogDir -Filter "superagent-service*.log" -File -ErrorAction SilentlyContinue
    if (-not $files) { return $null }
    foreach ($f in ($files | Sort-Object LastWriteTime -Descending)) {
        $m = Select-String -Path $f.FullName -Pattern 'dsh web: (http://127\.0\.0\.1:\d+/\?token=[\w\-]+)' | Select-Object -Last 1
        if ($m) { return $m.Matches[0].Groups[1].Value }
    }
    return $null
}

if (-not (Test-PanelListening)) {
    $env:PATH = "$nodeBin;$env:PATH"
    $stamp  = Get-Date -Format 'yyyyMMdd-HHmmss'
    $log    = Join-Path $LogDir "superagent-service_$stamp.log"
    $errLog = Join-Path $LogDir "superagent-service_$stamp.err.log"
    Start-Process -FilePath $dshCmd -ArgumentList '--profile', $ProfileName -WindowStyle Hidden `
        -RedirectStandardOutput $log -RedirectStandardError $errLog
    for ($i = 0; $i -lt 120; $i++) {
        if (Test-PanelListening) { break }
        Start-Sleep -Milliseconds 500
    }
    Start-Sleep -Seconds 2
}

$url = Get-PanelUrl
if (-not $url) { $url = "http://127.0.0.1:$Port/" }
Start-Process $url
