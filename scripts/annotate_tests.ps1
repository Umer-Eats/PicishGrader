param(
    [Parameter(Mandatory = $true)]
    [string]$ConfigPath
)

Add-Type -AssemblyName System.Drawing

if (-not (Test-Path $ConfigPath)) {
    throw "Config file not found: $ConfigPath"
}

$resolvedConfig = (Resolve-Path $ConfigPath).Path
$configDir = Split-Path -Parent $resolvedConfig
$config = Get-Content -Path $resolvedConfig -Raw | ConvertFrom-Json

$workspace = if ($config.workspace -and $config.workspace -ne ".") {
    $config.workspace
} else {
    $configDir
}

# Pick requested font if installed, otherwise fall back cleanly on any Windows device
$installedFonts = [System.Drawing.FontFamily]::Families | ForEach-Object { $_.Name }
$candidates = @()
if ($config.font) { $candidates += $config.font }
$candidates += @("Arial Rounded MT Bold", "Comic Sans MS", "Segoe Print", "Arial")

$fontName = ($candidates | Where-Object { $installedFonts -contains $_ } | Select-Object -First 1)
if (-not $fontName) { $fontName = "Arial" }

$fontSmall = New-Object System.Drawing.Font($fontName, 10, [System.Drawing.FontStyle]::Bold)
$fontMed   = New-Object System.Drawing.Font($fontName, 13, [System.Drawing.FontStyle]::Bold)
$fontLarge = New-Object System.Drawing.Font($fontName, 16, [System.Drawing.FontStyle]::Bold)

$brushes = @{
    "red"   = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(230, 210, 30, 30))
    "green" = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(230, 20, 145, 60))
    "blue"  = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(230, 25, 85, 205))
}
$bgBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(225, 255, 255, 255))

function Get-FontBySize([string]$size) {
    switch ($size) {
        "large" { return $fontLarge }
        "med"   { return $fontMed }
        default { return $fontSmall }
    }
}

function Get-BrushByColor([string]$color) {
    if ($brushes.ContainsKey($color)) { return $brushes[$color] }
    return $brushes["red"]
}

function Apply-Rotation($img, [int]$degrees) {
    switch ($degrees) {
        90  { $img.RotateFlip([System.Drawing.RotateFlipType]::Rotate90FlipNone) }
        180 { $img.RotateFlip([System.Drawing.RotateFlipType]::Rotate180FlipNone) }
        270 { $img.RotateFlip([System.Drawing.RotateFlipType]::Rotate270FlipNone) }
        default { }
    }
}

foreach ($page in $config.pages) {
    $inPath = if ([System.IO.Path]::IsPathRooted($page.input)) { $page.input } else { Join-Path $workspace $page.input }
    $outPath = if ([System.IO.Path]::IsPathRooted($page.output)) { $page.output } else { Join-Path $workspace $page.output }

    if (-not (Test-Path $inPath)) {
        Write-Warning "Skipping missing input file: $inPath"
        continue
    }

    $src = [System.Drawing.Image]::FromFile($inPath)
    $rot = if ($null -ne $page.rotate) { [int]$page.rotate } else { 0 }
    Apply-Rotation $src $rot

    $bmp = New-Object System.Drawing.Bitmap($src.Width, $src.Height, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
    $g.DrawImage($src, 0, 0, $src.Width, $src.Height)
    $src.Dispose()

    foreach ($ann in $page.annotations) {
        $font = Get-FontBySize $ann.size
        $brush = Get-BrushByColor $ann.color
        $text = [string]$ann.text
        $x = [float]$ann.x
        $y = [float]$ann.y

        $sz = $g.MeasureString($text, $font)
        $rect = New-Object System.Drawing.RectangleF(($x - 3), ($y - 1), ($sz.Width + 6), ($sz.Height + 1))
        $g.FillRectangle($bgBrush, $rect)
        $g.DrawString($text, $font, $brush, $x, $y)
    }

    $outDir = Split-Path -Parent $outPath
    if ($outDir -and -not (Test-Path $outDir)) {
        New-Item -ItemType Directory -Path $outDir -Force | Out-Null
    }

    $g.Dispose()
    $bmp.Save($outPath, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
    Write-Output "Saved: $outPath"
}
