# Draws the app icon (triangle with a koala) and writes koala.ico. Run: powershell -File make-icon.ps1
Add-Type -AssemblyName System.Drawing
$dir = Split-Path -Parent $MyInvocation.MyCommand.Path

function New-IconPng([int]$S){
  $bmp = New-Object System.Drawing.Bitmap $S, $S
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = 'AntiAlias'; $g.Clear([System.Drawing.Color]::Transparent)
  $k = $S / 256.0
  function P($x,$y){ New-Object System.Drawing.PointF ([single]($x*$k)), ([single]($y*$k)) }

  # Triangle (rounded look via thick pen of same colour)
  $tri = @((P 128 14), (P 246 230), (P 10 230))
  $br = New-Object System.Drawing.Drawing2D.LinearGradientBrush (P 128 14), (P 128 230), ([System.Drawing.Color]::FromArgb(255,255,150,200)), ([System.Drawing.Color]::FromArgb(255,214,70,150))
  $g.FillPolygon($br, $tri)
  $pen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(255,214,70,150)), ([single](14*$k))
  $pen.LineJoin = 'Round'; $g.DrawPolygon($pen, $tri)

  $gray  = [System.Drawing.Color]::FromArgb(255,150,158,170)
  $light = [System.Drawing.Color]::FromArgb(255,245,225,235)
  $dark  = [System.Drawing.Color]::FromArgb(255,45,40,55)
  function Oval($c,$x,$y,$w,$h){ $b = New-Object System.Drawing.SolidBrush $c; $g.FillEllipse($b, [single]($x*$k), [single]($y*$k), [single]($w*$k), [single]($h*$k)); $b.Dispose() }

  # Ears
  Oval $gray 62 112 62 62;  Oval $gray 132 112 62 62
  Oval $light 74 124 38 38; Oval $light 144 124 38 38
  # Head
  Oval $gray 82 120 92 84
  # Eyes
  Oval $dark 106 150 11 13; Oval $dark 139 150 11 13
  Oval ([System.Drawing.Color]::White) 110 152 4 4; Oval ([System.Drawing.Color]::White) 143 152 4 4
  # Nose
  Oval $dark 113 160 30 36

  $g.Dispose()
  $ms = New-Object System.IO.MemoryStream
  $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()
  return ,$ms.ToArray()
}

# Build .ico with PNG-compressed images
$sizes = 256,64,48,32,16
$pngs = $sizes | ForEach-Object { ,(New-IconPng $_) }
$out = New-Object System.IO.MemoryStream
$w = New-Object System.IO.BinaryWriter $out
$w.Write([uint16]0); $w.Write([uint16]1); $w.Write([uint16]$sizes.Count)
$offset = 6 + 16 * $sizes.Count
for($i=0; $i -lt $sizes.Count; $i++){
  $s = $sizes[$i]; $b = if($s -ge 256){0}else{$s}
  $w.Write([byte]$b); $w.Write([byte]$b); $w.Write([byte]0); $w.Write([byte]0)
  $w.Write([uint16]1); $w.Write([uint16]32)
  $w.Write([uint32]$pngs[$i].Length); $w.Write([uint32]$offset)
  $offset += $pngs[$i].Length
}
foreach($p in $pngs){ $w.Write($p) }
$w.Flush()
[System.IO.File]::WriteAllBytes((Join-Path $dir 'koala.ico'), $out.ToArray())
[System.IO.File]::WriteAllBytes((Join-Path $dir 'koala-preview.png'), (New-IconPng 256))
Write-Host 'Icon written.'
