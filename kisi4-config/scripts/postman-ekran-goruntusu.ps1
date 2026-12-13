param([string]$name, [double]$keep = 0.82)
Add-Type -AssemblyName System.Drawing
Add-Type @"
using System; using System.Runtime.InteropServices;
public class PW {
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int L, T, R, B; }
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr h, IntPtr hdc, uint f);
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
}
"@
[PW]::SetProcessDPIAware() | Out-Null
$p = Get-Process Postman | Where-Object { $_.MainWindowHandle -ne 0 } | Select-Object -First 1
$r = New-Object PW+RECT; [PW]::GetWindowRect($p.MainWindowHandle, [ref]$r) | Out-Null
$w = $r.R - $r.L; $h = $r.B - $r.T
$bmp = New-Object System.Drawing.Bitmap($w, $h)
$g = [System.Drawing.Graphics]::FromImage($bmp); $hdc = $g.GetHdc()
[PW]::PrintWindow($p.MainWindowHandle, $hdc, 2) | Out-Null
$g.ReleaseHdc($hdc); $g.Dispose()
# kenar bosluklarini ve sagdaki AI panelini kirp
$x0 = 8; $y0 = 8; $cw = [int]($w * $keep) - $x0; $ch = $h - $y0 - 8
$crop = $bmp.Clone((New-Object System.Drawing.Rectangle($x0, $y0, $cw, $ch)), $bmp.PixelFormat)
$dir = 'C:\Users\Emre\crapi\evidence\postman'; New-Item -ItemType Directory -Force $dir | Out-Null
$crop.Save("$dir\$name.png", [System.Drawing.Imaging.ImageFormat]::Png)
$crop.Dispose(); $bmp.Dispose()
"kaydedildi: $dir\$name.png ($cw x $ch)"
