# Combines slide-NNN.png files into sheets of six (2 columns, 3 rows), each slide
# labelled with its number: sheet-001-006.png, sheet-007-012.png, ...
param(
    [Parameter(Mandatory = $true)][string]$SlideDir,
    [Parameter(Mandatory = $true)][string]$OutDir,
    [int]$SlideWidth = 760
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$null = New-Item -ItemType Directory -Force -Path $OutDir
$outPath = (Resolve-Path -LiteralPath $OutDir).ProviderPath
$slides = @(Get-ChildItem -LiteralPath $SlideDir -Filter 'slide-*.png' | Sort-Object Name)
if ($slides.Count -eq 0) { throw "No slide images in $SlideDir" }

$first = [System.Drawing.Image]::FromFile($slides[0].FullName)
$slideHeight = [int]($SlideWidth * $first.Height / $first.Width)
$first.Dispose()
$label = 24
$font = New-Object System.Drawing.Font('Arial', 13, [System.Drawing.FontStyle]::Bold)

for ($start = 0; $start -lt $slides.Count; $start += 6) {
    $end = [Math]::Min($start + 6, $slides.Count)
    $rows = [int][Math]::Ceiling(($end - $start) / 2)
    $sheet = New-Object System.Drawing.Bitmap((2 * $SlideWidth), ($rows * ($slideHeight + $label)))
    $g = [System.Drawing.Graphics]::FromImage($sheet)
    $g.Clear([System.Drawing.Color]::LightGray)
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    for ($i = $start; $i -lt $end; $i++) {
        $x = (($i - $start) % 2) * $SlideWidth
        $y = [int][Math]::Floor(($i - $start) / 2) * ($slideHeight + $label)
        $img = [System.Drawing.Image]::FromFile($slides[$i].FullName)
        $scale = [Math]::Min($SlideWidth / $img.Width, $slideHeight / $img.Height)
        $g.DrawString("Slide $($i + 1)", $font, [System.Drawing.Brushes]::Black, ($x + 4), ($y + 2))
        $g.DrawImage($img, $x, ($y + $label), [int]($img.Width * $scale), [int]($img.Height * $scale))
        $img.Dispose()
    }
    $g.Dispose()
    $sheet.Save((Join-Path $outPath ('sheet-{0:D3}-{1:D3}.png' -f ($start + 1), $end)), [System.Drawing.Imaging.ImageFormat]::Png)
    $sheet.Dispose()
}
"Made $([int][Math]::Ceiling($slides.Count / 6)) sheets from $($slides.Count) slides in $outPath"
