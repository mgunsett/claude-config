# Instalador del flujo de modelos para Claude Code (Windows)
#
# Global (todos los proyectos de esta PC):
#   powershell -ExecutionPolicy Bypass -File .\instalar.ps1
#
# En un proyecto puntual (viaja con el repo del proyecto):
#   powershell -ExecutionPolicy Bypass -File .\instalar.ps1 -Proyecto "C:\ruta\al\proyecto"
#
# Opciones:
#   -Model sonnet|haiku|opus|opusplan   modelo de la sesion principal (por defecto sonnet)
#   -SinModelo                          no toca la clave "model" de settings.json
param(
  [string]$Proyecto = '',
  [ValidateSet('sonnet', 'haiku', 'opus', 'opusplan')]
  [string]$Model = 'sonnet',
  [switch]$SinModelo
)

$ErrorActionPreference = 'Stop'
$Kit  = Split-Path -Parent $MyInvocation.MyCommand.Path
$Src  = Join-Path $Kit 'claude'
$Utf8 = New-Object System.Text.UTF8Encoding($false)   # UTF-8 sin BOM

if ($Proyecto) {
  if (-not (Test-Path $Proyecto -PathType Container)) {
    Write-Host "ERROR: no existe la carpeta del proyecto: $Proyecto" -ForegroundColor Red
    exit 1
  }
  $Root     = (Resolve-Path $Proyecto).Path
  $Dest     = Join-Path $Root '.claude'
  $ClaudeMd = Join-Path $Root 'CLAUDE.md'          # CLAUDE.md del proyecto (raiz)
  $Modo     = "proyecto $Root"
} else {
  $Root     = $null
  $Dest     = Join-Path $env:USERPROFILE '.claude'
  $ClaudeMd = Join-Path $Dest 'CLAUDE.md'          # CLAUDE.md global del usuario
  $Modo     = "global $Dest"
}
$Stamp  = Get-Date -Format 'yyyyMMdd-HHmmss'
$Backup = Join-Path $Dest "backup-flujo-$Stamp"

Write-Host ""
Write-Host "== Instalando flujo de modelos ($Modo) ==" -ForegroundColor Cyan

foreach ($d in @($Dest, (Join-Path $Dest 'agents'), (Join-Path $Dest 'commands'))) {
  New-Item -ItemType Directory -Force -Path $d | Out-Null
}

function Backup-File([string]$Path, [string]$SubDir) {
  if (Test-Path $Path) {
    $dir = Join-Path $Backup $SubDir
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    Copy-Item $Path (Join-Path $dir (Split-Path $Path -Leaf)) -Force
  }
}

# 1) Agentes y comandos
foreach ($sub in @('agents', 'commands')) {
  Write-Host "`n[$sub]"
  Get-ChildItem (Join-Path $Src $sub) -Filter *.md -File | ForEach-Object {
    $target = Join-Path (Join-Path $Dest $sub) $_.Name
    Backup-File $target $sub
    Copy-Item $_.FullName $target -Force
    Write-Host "  + $target"
  }
}

# 2) settings.json: solo cambia la clave "model", conserva el resto
if (-not $SinModelo) {
  Write-Host "`n[settings.json]"
  $SettingsPath = Join-Path $Dest 'settings.json'
  $settings = New-Object PSObject
  if (Test-Path $SettingsPath) {
    Backup-File $SettingsPath ''
    $raw = [System.IO.File]::ReadAllText($SettingsPath)
    if (-not [string]::IsNullOrWhiteSpace($raw)) {
      try { $settings = $raw | ConvertFrom-Json }
      catch {
        Write-Host "  ERROR: $SettingsPath no es JSON valido. Corregilo y volve a ejecutar." -ForegroundColor Red
        exit 1
      }
    }
  }
  if ($settings.PSObject.Properties.Name -contains 'model') { $settings.model = $Model }
  else { $settings | Add-Member -NotePropertyName 'model' -NotePropertyValue $Model }
  [System.IO.File]::WriteAllText($SettingsPath, ($settings | ConvertTo-Json -Depth 50), $Utf8)
  Write-Host "  + model = $Model"
}

# 3) CLAUDE.md: inserta o reemplaza el bloque entre marcadores
Write-Host "`n[CLAUDE.md]"
$Start = '<!-- FLUJO-MODELOS:INICIO -->'
$End   = '<!-- FLUJO-MODELOS:FIN -->'
$Block = [System.IO.File]::ReadAllText((Join-Path $Src 'flujo-modelos.md'), [System.Text.Encoding]::UTF8).Trim()
if (-not $SinModelo -and $Model -ne 'sonnet') {
  $Block = $Block.Replace('(modelo principal: Sonnet)', "(modelo principal: $Model)")
}
$Wrapped = "$Start`r`n$Block`r`n$End"
if (Test-Path $ClaudeMd) {
  Backup-File $ClaudeMd ''
  $current = [System.IO.File]::ReadAllText($ClaudeMd, [System.Text.Encoding]::UTF8)
  $pattern = [regex]::Escape($Start) + '[\s\S]*?' + [regex]::Escape($End)
  if ([regex]::IsMatch($current, $pattern)) {
    $new = [regex]::Replace($current, $pattern, [System.Text.RegularExpressions.MatchEvaluator] { param($m) $Wrapped })
    Write-Host "  ~ bloque del flujo actualizado en $ClaudeMd"
  } else {
    $new = $current.TrimEnd() + "`r`n`r`n" + $Wrapped + "`r`n"
    Write-Host "  + bloque del flujo agregado al final de $ClaudeMd (tu contenido se conserva)"
  }
} else {
  $new = $Wrapped + "`r`n"
  Write-Host "  + $ClaudeMd creado"
}
[System.IO.File]::WriteAllText($ClaudeMd, $new, $Utf8)

# 4) Solo proyecto: ignorar capturas y backups en git
if ($Root) {
  Write-Host "`n[.gitignore]"
  $GitIgnore = Join-Path $Root '.gitignore'
  $lines = @()
  if (Test-Path $GitIgnore) { $lines = [System.IO.File]::ReadAllLines($GitIgnore) }
  $add = @('previews/', '.claude/backup-flujo-*/') | Where-Object { $lines -notcontains $_ }
  if ($add) {
    $text = ''
    if (Test-Path $GitIgnore) { $text = [System.IO.File]::ReadAllText($GitIgnore).TrimEnd() + "`r`n" }
    $text += "`r`n# Flujo de modelos (Claude Code)`r`n" + ($add -join "`r`n") + "`r`n"
    [System.IO.File]::WriteAllText($GitIgnore, $text, $Utf8)
    $add | ForEach-Object { Write-Host "  + $_" }
  } else { Write-Host "  = sin cambios" }
}

if (Test-Path $Backup) { Write-Host "`nBackup de lo anterior en: $Backup" -ForegroundColor Yellow }
Write-Host "`nListo. Cerra y volve a abrir Claude Code, y verifica con /agents y /model." -ForegroundColor Green
if ($Root) { Write-Host "Recorda hacer commit de .claude/ y CLAUDE.md en el proyecto para que viajen con el repo." -ForegroundColor Green }
