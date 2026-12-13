# T4 testleri icin kanit goruntuleri: gercek curl ciktisini PNG'ye cevirir (yalnizca localhost)
Add-Type -AssemblyName System.Drawing
$base = 'http://localhost:8888'
$dir = 'C:\Users\Emre\crapi\evidence'
New-Item -ItemType Directory -Force $dir | Out-Null
$acc = @{}; Get-Content 'C:\Users\Emre\crapi\t4-test-account.txt' | ForEach-Object { $k,$v = $_ -split '=',2; $acc[$k] = $v }
$lb = @{ email = $acc.email; password = $acc.password } | ConvertTo-Json -Compress
$tmp = "$env:TEMP\t4body.json"; Set-Content $tmp $lb -NoNewline
$tok = ((curl.exe -s -X POST "$base/identity/api/auth/login" -H 'Content-Type: application/json' --data-binary "@$tmp") | ConvertFrom-Json).token

function Run($method, $path, $hdrs = @(), $body = $null, $auth = $true) {
  $args = @('-s','-i','-X',$method,"$base$path")
  $shown = "curl -i -X $method $base$path"
  foreach ($h in $hdrs) { $args += @('-H',$h); $shown += " -H `"$h`"" }
  if ($auth) { $args += @('-H',"Authorization: Bearer $tok"); $shown += ' -H "Authorization: Bearer <token>"' }
  if ($null -ne $body) { Set-Content $tmp $body -NoNewline; $args += @('-H','Content-Type: application/json','--data-binary',"@$tmp"); $shown += " -d '$body'" }
  if ($method -eq 'HEAD') { $args = $args | Where-Object { $_ -ne '-X' -and $_ -ne 'HEAD' }; $args += '-I' }
  $out = (& curl.exe @args) -join "`n"
  $lines = $out -split "`n" | ForEach-Object { $_.TrimEnd("`r") }
  $lines = $lines | ForEach-Object { if ($_.Length -gt 150) { $_.Substring(0,150) + ' ...' } else { $_ } }
  if ($lines.Count -gt 26) { $lines = $lines[0..25] + '... [kisaltildi]' }
  return @("PS> $shown") + $lines + ''
}

function Save($name, $title, $blocks) {
  $text = @("# $title  |  $(Get-Date -Format 'dd.MM.yyyy HH:mm')", '') + $blocks
  $font = New-Object System.Drawing.Font('Consolas', 13)
  $lh = 20; $w = 1500; $h = 40 + $lh * $text.Count
  $bmp = New-Object System.Drawing.Bitmap($w, $h)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.TextRenderingHint = 'ClearTypeGridFit'
  $g.Clear([System.Drawing.Color]::FromArgb(12,12,12))
  $y = 20
  foreach ($l in $text) {
    $c = [System.Drawing.Color]::FromArgb(204,204,204)
    if ($l -like 'PS>*') { $c = [System.Drawing.Color]::FromArgb(249,241,165) }
    elseif ($l -like '# *') { $c = [System.Drawing.Color]::FromArgb(97,214,214) }
    elseif ($l -match '^HTTP/\S+ 5') { $c = [System.Drawing.Color]::FromArgb(231,72,86) }
    elseif ($l -match '^HTTP/') { $c = [System.Drawing.Color]::FromArgb(22,198,12) }
    elseif ($l.StartsWith('Server:', 'OrdinalIgnoreCase') -or $l.StartsWith('Access-Control-Allow-', 'OrdinalIgnoreCase') -or $l.StartsWith('Otp was not found')) { $c = [System.Drawing.Color]::FromArgb(231,72,86) }
    $b = New-Object System.Drawing.SolidBrush($c)
    $g.DrawString($l, $font, $b, 20, $y); $y += $lh
  }
  $bmp.Save("$dir\$name", [System.Drawing.Imaging.ImageFormat]::Png)
  $g.Dispose(); $bmp.Dispose()
  "kaydedildi: $dir\$name"
}

Save 'T4-01.png' 'T4-01 Dokumantasyon erisimi (girissiz)' ((Run GET '/swagger-ui.html' @() $null $false) + (Run GET '/identity/v3/api-docs' @() $null $false) + (Run GET '/workshop/api/docs' @() $null $false))
Save 'T4-02.png' 'T4-02 HTTP metodlari' ((Run OPTIONS '/workshop/api/shop/products') + (Run PATCH '/identity/api/v2/user/dashboard'))
Save 'T4-03.png' 'T4-03 CORS - yabanci Origin' ((Run GET '/identity/api/v2/user/dashboard' @('Origin: https://evil.example')) + (Run GET '/community/api/v2/community/posts/recent' @('Origin: https://evil.example')))
Save 'T4-03b.png' 'T4-03 CORS - preflight' (Run OPTIONS '/identity/api/v2/user/dashboard' @('Origin: https://evil.example','Access-Control-Request-Method: GET','Access-Control-Request-Headers: authorization') $null $false)
Save 'T4-04.png' 'T4-04 Hata mesajlari' ((Run GET '/identity/api/v2/user/bu-yol-yok') + (Run POST '/workshop/api/shop/products' @() '{"name": ') + (Run GET '/community/api/v2/bu-yol-yok'))
Save 'T4-05.png' "T4-05 Response header'lari" ((Run GET '/workshop/api/shop/products') + (Run GET '/community/api/v2/community/posts/recent'))
$otp = (@{ email = $acc.email; otp = '0000'; password = 'Gecersiz123!' } | ConvertTo-Json -Compress)
Save 'T4-06.png' 'T4-06 Eski API surumleri (check-otp v3 / v2 / v1)' ((Run POST '/identity/api/auth/v3/check-otp' @() $otp $false) + (Run POST '/identity/api/auth/v2/check-otp' @() $otp $false) + (Run POST '/identity/api/auth/v1/check-otp' @() $otp $false))
Remove-Item $tmp -ErrorAction SilentlyContinue
