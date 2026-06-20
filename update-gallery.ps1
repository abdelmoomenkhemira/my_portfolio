$workDir = Join-Path $PSScriptRoot "work"
$htmlFile = Join-Path $PSScriptRoot "index.html"

$exclude = @('logow.png', 'download1.png', 'tr.png')
$files = Get-ChildItem -Path $workDir -File | Where-Object { $_.Name -notin $exclude -and $_.Extension -in '.png', '.jpg', '.jpeg', '.webp', '.gif', '.bmp' } | Sort-Object Name

function Get-CleanName {
  param([string]$name)
  $base = [System.IO.Path]::GetFileNameWithoutExtension($name)
  if ([string]::IsNullOrWhiteSpace($base)) { return 'Untitled' }

  if ($base -match '^\d') { return 'Untitled' }

  # Handle all-caps names (e.g. BIRD)
  if ($base -cmatch '^[A-Z][A-Z\s]+$' -and $base.Length -ge 3) {
    return $base.Trim()
  }

  $clean = $base -replace '\s*\(\d+\)', ''
  $clean = $clean -replace '[-_]', ' '

  # Convert standalone numbers to Roman numerals (e.g. "Pomegranates 1" → "Pomegranates I")
  $clean = $clean -replace '\b1\b', '__ROMAN_I__'
  $clean = $clean -replace '\b2\b', '__ROMAN_II__'
  $clean = $clean -replace '\b3\b', '__ROMAN_III__'
  $clean = $clean -replace '\b4\b', '__ROMAN_IV__'
  $clean = $clean -replace '\b5\b', '__ROMAN_V__'

  # Remove trailing digits attached to a word (e.g. "drake2" → "drake")
  $clean = $clean -replace '(\S)(\d+)$', '$1'

  # Title case
  $clean = (Get-Culture).TextInfo.ToTitleCase($clean.ToLower())

  # Restore Roman numerals
  $clean = $clean -replace '__Roman_I__', 'I'
  $clean = $clean -replace '__Roman_II__', 'II'
  $clean = $clean -replace '__Roman_III__', 'III'
  $clean = $clean -replace '__Roman_IV__', 'IV'
  $clean = $clean -replace '__Roman_V__', 'V'

  # Special fixes
  $clean = $clean -replace '\bMac Demarco\b', 'Mac DeMarco'
  $clean = $clean -replace '\bZz\b', 'ZZ'

  return $clean.Trim()
}

$entries = @()
foreach ($f in $files) {
  $relative = "work/$($f.Name)"
  $name = Get-CleanName $f.Name
  $entries += "  { file: '$relative', name: '$name' }"
}

$newArray = "const images = [`n" + ($entries -join ",`n") + "`n];"

$content = Get-Content $htmlFile -Raw
$content = $content -replace 'const images = \[[\s\S]*?\];', $newArray
Set-Content $htmlFile -Value $content -NoNewline

Write-Host "Gallery updated with $($entries.Count) works."
