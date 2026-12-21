# Draws the app icon (triangle with a koala) and writes koala.ico. Run: powershell -File make-icon.ps1
Add-Type -AssemblyName System.Drawing
$dir = Split-Path -Parent $MyInvocation.MyCommand.Path

function New-IconPng([int]$S){
  $bmp = New-Object System.Drawing.Bitmap $S, $S
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = 'AntiAlias'; $g.Clear([System.Drawing.Color]::Transparent)
  $k = $S / 256.0
  function P($x,$y){ New-Object System.Drawing.PointF ([single]($x*$k)), ([single]($y*$k)) }

  # Glowing ring around a black circle
  $glow = @(@(34,22),@(26,34),@(18,60),@(11,95),@(6,140))
  foreach($gl in $glow){
    $gp = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb($gl[1],255,90,190)), ([single]($gl[0]*$k))
    $g.DrawEllipse($gp, [single](24*$k), [single](24*$k), [single](208*$k), [single](208*$k)); $gp.Dispose()
  }
  $bb = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255,8,8,12))
  $g.FillEllipse($bb, [single](24*$k), [single](24*$k), [single](208*$k), [single](208*$k))
  $rp = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(255,255,170,220)), ([single](4*$k))
  $g.DrawEllipse($rp, [single](24*$k), [single](24*$k), [single](208*$k), [single](208*$k))

  $gray  = [System.Drawing.Color]::FromArgb(255,160,168,180)
  $light = [System.Drawing.Color]::FromArgb(255,250,215,230)
  $dark  = [System.Drawing.Color]::FromArgb(255,40,36,50)
  function Oval($c,$x,$y,$w,$h){ $b = New-Object System.Drawing.SolidBrush $c; $g.FillEllipse($b, [single]($x*$k), [single]($y*$k), [single]($w*$k), [single]($h*$k)); $b.Dispose() }

  # Ears, head
  Oval $gray 42 54 70 70;  Oval $gray 144 54 70 70
  Oval $light 56 68 42 42; Oval $light 158 68 42 42
  Oval $gray 56 72 144 128
  # Eyes
  Oval $dark 94 116 16 20; Oval $dark 146 116 16 20
  Oval ([System.Drawing.Color]::White) 99 120 5 5; Oval ([System.Drawing.Color]::White) 151 120 5 5
  # Nose
  Oval $dark 108 128 40 46
  # Smile
  $sp = New-Object System.Drawing.Pen $dark, ([single](6*$k))
  $sp.StartCap = 'Round'; $sp.EndCap = 'Round'
  $g.DrawArc($sp, [single](90*$k), [single](140*$k), [single](76*$k), [single](52*$k), [single]20, [single]140)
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

