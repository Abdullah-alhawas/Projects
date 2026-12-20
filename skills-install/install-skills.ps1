# Installs every skill into %USERPROFILE%\.claude\skills (personal skills, used by Claude Code in VS Code and the CLI).
# Works from the claude-skills folder or from claude-skills.zip placed next to this script.
# Replaces only same-named skill folders; leaves everything else untouched.
$ErrorActionPreference = 'Stop'
$src = Join-Path $PSScriptRoot 'claude-skills'
$zip = Join-Path $PSScriptRoot 'claude-skills.zip'
if (Test-Path $zip) {
  if (Test-Path $src) { Remove-Item -Recurse -Force $src }
  Expand-Archive -Path $zip -DestinationPath $PSScriptRoot -Force
}
if (-not (Test-Path $src)) { Write-Host "Not found: $src or $zip" -ForegroundColor Red; exit 1 }
$dst = Join-Path $env:USERPROFILE '.claude\skills'
New-Item -ItemType Directory -Force -Path $dst | Out-Null
$n = 0; $bad = 0
Get-ChildItem -Directory $src | ForEach-Object {
  $t = Join-Path $dst $_.Name
  if (Test-Path $t) { Remove-Item -Recurse -Force $t }
  Copy-Item -Recurse $_.FullName $t
  $f = Join-Path $t 'SKILL.md'
  if ((Test-Path $f) -and ((Get-Content $f -TotalCount 1 -Encoding UTF8) -eq '---')) { $n++; Write-Host "OK  $($_.Name)" }
  else { $bad++; Write-Host "BAD $($_.Name) (SKILL.md missing or no front matter)" -ForegroundColor Red }
}
Write-Host "`nInstalled $n skills to $dst ($bad bad)"
Write-Host "Now fully close VS Code and open it again, then type / in the Claude Code chat to see the skills."
