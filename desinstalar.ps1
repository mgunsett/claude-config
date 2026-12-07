# Desinstala el flujo de modelos de Claude Code (Windows)
#   Global:   powershell -ExecutionPolicy Bypass -File .\desinstalar.ps1
#   Proyecto: powershell -ExecutionPolicy Bypass -File .\desinstalar.ps1 -Proyecto "C:\ruta\al\proyecto"
param([string]$Proyecto = '')

$ErrorActionPreference = 'Stop'
$Utf8 = New-Object System.Text.UTF8Encoding($false)

if ($Proyecto) {
  $Root     = (Resolve-Path $Proyecto).Path
  $Dest     = Join-Path $Root '.claude'
  $ClaudeMd = Join-Path $Root 'CLAUDE.md'
} else {
  $Dest     = Join-Path $env:USERPROFILE '.claude'
  $ClaudeMd = Join-Path $Dest 'CLAUDE.md'
}

$files = @(
  'agents\asistente-haiku.md', 'agents\dev-sonnet.md', 'agents\disenador-opus.md',
  'commands\modo-libre.md', 'commands\modo-flujo.md',
  'commands\con-haiku.md', 'commands\con-sonnet.md', 'commands\con-opus.md'
)
foreach ($f in $files) {
  $p = Join-Path $Dest $f
  if (Test-Path $p) { Remove-Item $p -Force; Write-Host "  - $p" }
}

if (Test-Path $ClaudeMd) {
  $current = [System.IO.File]::ReadAllText($ClaudeMd, [System.Text.Encoding]::UTF8)
  $pattern = '(\r?\n)*' + [regex]::Escape('<!-- FLUJO-MODELOS:INICIO -->') + '[\s\S]*?' + [regex]::Escape('<!-- FLUJO-MODELOS:FIN -->') + '(\r?\n)?'
  $new = [regex]::Replace($current, $pattern, '')
  [System.IO.File]::WriteAllText($ClaudeMd, $new, $Utf8)
  Write-Host "  - bloque del flujo quitado de $ClaudeMd"
}

$SettingsPath = Join-Path $Dest 'settings.json'
if (Test-Path $SettingsPath) {
  $raw = [System.IO.File]::ReadAllText($SettingsPath)
  if (-not [string]::IsNullOrWhiteSpace($raw)) {
    $settings = $raw | ConvertFrom-Json
    if ($settings.PSObject.Properties.Name -contains 'model') {
      $settings.PSObject.Properties.Remove('model')
      [System.IO.File]::WriteAllText($SettingsPath, ($settings | ConvertTo-Json -Depth 50), $Utf8)
      Write-Host "  - clave 'model' quitada de $SettingsPath"
    }
  }
}
Write-Host "`nDesinstalado. Los backups (backup-flujo-*) siguen en $Dest" -ForegroundColor Green
