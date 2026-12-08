Add-Type -AssemblyName System.Drawing

New-Item -ItemType Directory -Path 'assets\icon' -Force | Out-Null

$size = 1024
$bitmap = New-Object System.Drawing.Bitmap($size, $size)
$graphics = [System.Drawing.Graphics]::FromImage($bitmap)
$graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality

$white = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 255, 255))
$orange = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 183, 3))
$dark = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(11, 31, 58))
$orangePen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(255, 183, 3), 26)
$whitePen = New-Object System.Drawing.Pen([System.Drawing.Color]::White, 20)

$graphics.Clear([System.Drawing.Color]::FromArgb(11, 31, 58))

$graphics.DrawEllipse($orangePen, 330, 130, 260, 260)
$graphics.DrawLine($whitePen, 460, 260, 460, 190)
$graphics.DrawLine($whitePen, 460, 260, 525, 300)

$graphics.FillRectangle($white, 150, 430, 420, 250)
$graphics.FillRectangle($orange, 190, 470, 230, 26)

$cabin = @(
    (New-Object System.Drawing.PointF(570, 480)),
    (New-Object System.Drawing.PointF(760, 480)),
    (New-Object System.Drawing.PointF(860, 580)),
    (New-Object System.Drawing.PointF(860, 680)),
    (New-Object System.Drawing.PointF(570, 680))
)
$graphics.FillPolygon($white, $cabin)

$graphics.FillEllipse($dark, 250, 650, 140, 140)
$graphics.DrawEllipse($whitePen, 250, 650, 140, 140)
$graphics.FillEllipse($dark, 730, 650, 140, 140)
$graphics.DrawEllipse($whitePen, 730, 650, 140, 140)

$bitmap.Save('assets\icon\app_icon.png', [System.Drawing.Imaging.ImageFormat]::Png)
$graphics.Dispose()
$bitmap.Dispose()

Write-Output 'Created assets\icon\app_icon.png'
