Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

[System.Windows.Forms.Application]::EnableVisualStyles()

$apps = @(
    @{ Name = "Google Chrome";   Id = "Google.Chrome" }
    @{ Name = "Far Manager";     Id = "FarManager.FarManager" }
    @{ Name = "WinRAR";          Id = "RARLab.WinRAR" }
    @{ Name = "Zettlr";          Id = "Zettlr.Zettlr" }
    @{ Name = "System Informer"; Id = "WinsiderSS.SystemInformer" }
)

if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    [System.Windows.Forms.MessageBox]::Show(
        "Команда winget не найдена. Убедитесь, что App Installer установлен и обновлён из Microsoft Store.",
        "Ошибка",
        [System.Windows.Forms.MessageBoxButtons]::OK,
        [System.Windows.Forms.MessageBoxIcon]::Error
    ) | Out-Null
    exit 1
}

$form = New-Object System.Windows.Forms.Form
$form.Text = "Установка программ"
$form.ClientSize = New-Object System.Drawing.Size(380, 310)
$form.StartPosition = "CenterScreen"
$form.FormBorderStyle = [System.Windows.Forms.FormBorderStyle]::FixedDialog
$form.MaximizeBox = $false
$form.TopMost = $true

$label = New-Object System.Windows.Forms.Label
$label.Text = "Выберите программы для установки:"
$label.Location = New-Object System.Drawing.Point(15, 12)
$label.AutoSize = $true
$form.Controls.Add($label)

$list = New-Object System.Windows.Forms.CheckedListBox
$list.Location = New-Object System.Drawing.Point(15, 36)
$list.Size = New-Object System.Drawing.Size(350, 180)
$list.CheckOnClick = $true

foreach ($app in $apps) {
    [void]$list.Items.Add("$($app.Name)  [$($app.Id)]", $true)
}
$form.Controls.Add($list)

$btnSelectAll = New-Object System.Windows.Forms.Button
$btnSelectAll.Text = "Выбрать всё"
$btnSelectAll.Location = New-Object System.Drawing.Point(15, 224)
$btnSelectAll.Size = New-Object System.Drawing.Size(110, 28)
$btnSelectAll.Add_Click({
    for ($i = 0; $i -lt $list.Items.Count; $i++) {
        $list.SetItemChecked($i, $true)
    }
})
$form.Controls.Add($btnSelectAll)

$btnClearAll = New-Object System.Windows.Forms.Button
$btnClearAll.Text = "Снять всё"
$btnClearAll.Location = New-Object System.Drawing.Point(132, 224)
$btnClearAll.Size = New-Object System.Drawing.Size(110, 28)
$btnClearAll.Add_Click({
    for ($i = 0; $i -lt $list.Items.Count; $i++) {
        $list.SetItemChecked($i, $false)
    }
})
$form.Controls.Add($btnClearAll)

$btnInstall = New-Object System.Windows.Forms.Button
$btnInstall.Text = "Установить выбранное"
$btnInstall.Location = New-Object System.Drawing.Point(15, 262)
$btnInstall.Size = New-Object System.Drawing.Size(245, 34)
$btnInstall.DialogResult = [System.Windows.Forms.DialogResult]::OK
$form.Controls.Add($btnInstall)

$btnCancel = New-Object System.Windows.Forms.Button
$btnCancel.Text = "Отмена"
$btnCancel.Location = New-Object System.Drawing.Point(268, 262)
$btnCancel.Size = New-Object System.Drawing.Size(97, 34)
$btnCancel.DialogResult = [System.Windows.Forms.DialogResult]::Cancel
$form.Controls.Add($btnCancel)

$form.AcceptButton = $btnInstall
$form.CancelButton = $btnCancel

$dialogResult = $form.ShowDialog()
$form.Dispose()

if ($dialogResult -ne [System.Windows.Forms.DialogResult]::OK) {
    Write-Host "Установка отменена пользователем." -ForegroundColor Yellow
    exit 0
}

$selected = @()
for ($i = 0; $i -lt $apps.Count; $i++) {
    if ($list.GetItemChecked($i)) {
        $selected += $apps[$i]
    }
}

if ($selected.Count -eq 0) {
    Write-Host "Ни одна программа не выбрана." -ForegroundColor Yellow
    exit 0
}

$alreadyInstalledCodes = @(
    -1978335189 # 0x8A15002B: APPINSTALLER_CLI_ERROR_UPDATE_NOT_APPLICABLE (уже установлена актуальная версия)
    -1978335135 # 0x8A150061: APPINSTALLER_CLI_ERROR_PACKAGE_ALREADY_INSTALLED (пакет уже установлен)
)

$failed = @()
foreach ($app in $selected) {
    Write-Host "`n==> Установка $($app.Name) ($($app.Id))..." -ForegroundColor Cyan
    winget install --id=$($app.Id) -e --accept-package-agreements --accept-source-agreements
    if ($LASTEXITCODE -eq 0) {
        Write-Host "Готово: $($app.Name)" -ForegroundColor Green
    } elseif ($alreadyInstalledCodes -contains $LASTEXITCODE) {
        Write-Host "Пропущено: $($app.Name) — уже установлена актуальная версия." -ForegroundColor Yellow
    } else {
        Write-Host "Ошибка при установке $($app.Name) (код: $LASTEXITCODE)" -ForegroundColor Red
        $failed += $app.Name
    }
}

Write-Host "`n========================================" -ForegroundColor DarkGray
if ($failed.Count -eq 0) {
    Write-Host "Обработка выбранных программ завершена без ошибок." -ForegroundColor Green
} else {
    Write-Host "Завершено с ошибками для: $($failed -join ', ')" -ForegroundColor Red
}
