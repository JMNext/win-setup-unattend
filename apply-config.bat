@echo off
chcp 65001 >nul
set "ROOT=%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command ^
  "$root = $env:ROOT.TrimEnd('\');" ^
  "$iniPath = Join-Path $root 'unattend.config.ini';" ^
  "$xmlPath = Join-Path $root 'autounattend.xml';" ^
  "if (-not (Test-Path -LiteralPath $iniPath)) { Write-Host 'ERROR: unattend.config.ini not found!' -ForegroundColor Red; exit 1 }" ^
  "if (-not (Test-Path -LiteralPath $xmlPath)) { Write-Host 'ERROR: autounattend.xml not found!' -ForegroundColor Red; exit 1 }" ^
  "$cfg = @{};" ^
  "foreach ($raw in (Get-Content -LiteralPath $iniPath -Encoding UTF8)) {" ^
  "  $line = $raw.Trim();" ^
  "  if ($line -and -not $line.StartsWith('#') -and -not $line.StartsWith(';') -and -not $line.StartsWith('[')) {" ^
  "    $idx = $line.IndexOf('=');" ^
  "    if ($idx -gt 0) { $cfg[$line.Substring(0, $idx).Trim()] = $line.Substring($idx + 1).Trim(); }" ^
  "  }" ^
  "}" ^
  "$userName = if ($cfg['UserName']) { $cfg['UserName'] } else { 'User' };" ^
  "$password = if ($null -ne $cfg['Password']) { $cfg['Password'] } else { '' };" ^
  "$computerName = if ($cfg['ComputerName']) { $cfg['ComputerName'] } else { 'Workstation-PC' };" ^
  "[xml]$doc = Get-Content -LiteralPath $xmlPath -Encoding UTF8;" ^
  "$ns = New-Object System.Xml.XmlNamespaceManager($doc.NameTable);" ^
  "$ns.AddNamespace('u', 'urn:schemas-microsoft-com:unattend');" ^
  "$pcNode = $doc.SelectSingleNode(\"//u:settings[@pass='specialize']/u:component[@name='Microsoft-Windows-Shell-Setup']/u:ComputerName\", $ns);" ^
  "if ($pcNode) { $pcNode.InnerText = $computerName; }" ^
  "$accName = $doc.SelectSingleNode(\"//u:settings[@pass='oobeSystem']/u:component[@name='Microsoft-Windows-Shell-Setup']/u:UserAccounts/u:LocalAccounts/u:LocalAccount/u:Name\", $ns);" ^
  "if ($accName) { $accName.InnerText = $userName; }" ^
  "$accPass = $doc.SelectSingleNode(\"//u:settings[@pass='oobeSystem']/u:component[@name='Microsoft-Windows-Shell-Setup']/u:UserAccounts/u:LocalAccounts/u:LocalAccount/u:Password/u:Value\", $ns);" ^
  "if ($accPass) { $accPass.InnerText = $password; }" ^
  "$autoUser = $doc.SelectSingleNode(\"//u:settings[@pass='oobeSystem']/u:component[@name='Microsoft-Windows-Shell-Setup']/u:AutoLogon/u:Username\", $ns);" ^
  "if ($autoUser) { $autoUser.InnerText = $userName; }" ^
  "$autoPass = $doc.SelectSingleNode(\"//u:settings[@pass='oobeSystem']/u:component[@name='Microsoft-Windows-Shell-Setup']/u:AutoLogon/u:Password/u:Value\", $ns);" ^
  "if ($autoPass) { $autoPass.InnerText = $password; }" ^
  "$utf8 = New-Object System.Text.UTF8Encoding($false);" ^
  "$sw = New-Object System.IO.StreamWriter($xmlPath, $false, $utf8);" ^
  "$doc.Save($sw);" ^
  "$sw.Close();" ^
  "Write-Host 'Updated autounattend.xml successfully:' -ForegroundColor Green;" ^
  "Write-Host ('  UserName     : ' + $userName);" ^
  "Write-Host ('  Password     : ' + $(if ($password) { '***' } else { '(empty)' }));" ^
  "Write-Host ('  ComputerName : ' + $computerName);"
pause
