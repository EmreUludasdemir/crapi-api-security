# crAPI - 5.4 Endpoint Exposure & Configuration testleri (yalnizca localhost)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Net.Http
$base = 'http://localhost:8888'
$outDir = 'C:\Users\Emre\crapi'
$handler = New-Object System.Net.Http.HttpClientHandler
$handler.AllowAutoRedirect = $false
$client = New-Object System.Net.Http.HttpClient($handler)
$client.Timeout = [TimeSpan]::FromSeconds(30)

function Send($id, $method, $path, $body = $null, $headers = @{}, $token = $null) {
  $req = New-Object System.Net.Http.HttpRequestMessage((New-Object System.Net.Http.HttpMethod($method)), "$base$path")
  foreach ($k in $headers.Keys) { [void]$req.Headers.TryAddWithoutValidation($k, $headers[$k]) }
  if ($token) { [void]$req.Headers.TryAddWithoutValidation('Authorization', "Bearer $token") }
  if ($null -ne $body) { $req.Content = New-Object System.Net.Http.StringContent($body, [Text.Encoding]::UTF8, 'application/json') }
  $sw = [Diagnostics.Stopwatch]::StartNew()
  try {
    $resp = $client.SendAsync($req).Result
    $text = $resp.Content.ReadAsStringAsync().Result
    $h = [ordered]@{}
    foreach ($x in $resp.Headers) { $h[$x.Key] = ($x.Value -join ', ') }
    foreach ($x in $resp.Content.Headers) { $h[$x.Key] = ($x.Value -join ', ') }
    $code = [int]$resp.StatusCode
  } catch { $text = "ISTEK HATASI: $($_.Exception.InnerException.Message)"; $h = @{}; $code = 0 }
  $sw.Stop()
  if ($text.Length -gt 800) { $text = $text.Substring(0, 800) + '...[kisaltildi]' }
  [pscustomobject]@{ id = $id; method = $method; path = $path; reqHeaders = $headers; status = $code; ms = $sw.ElapsedMilliseconds; headers = $h; body = $text }
}

# Test hesabi (bu oturumda uretildi)
$rand = Get-Random -Minimum 100000 -Maximum 999999
$email = "t4bot$rand@example.com"
$pass = "T4test!$rand" + "Aa"
$num = "90" + (Get-Random -Minimum 10000000 -Maximum 99999999)
"email=$email`npassword=$pass`nnumber=$num" | Set-Content "$outDir\t4-test-account.txt"

$r = @()
$r += Send 'SETUP-signup' 'POST' '/identity/api/auth/signup' (@{ name = 't4bot'; email = $email; number = $num; password = $pass } | ConvertTo-Json)
$login = Send 'SETUP-login' 'POST' '/identity/api/auth/login' (@{ email = $email; password = $pass } | ConvertTo-Json)
$r += $login
$tok = $null
try { $tok = ($login.body | ConvertFrom-Json).token } catch {}
$login.body = '[token gizlendi]'

$evil = @{ Origin = 'https://evil.example' }
$otp = (@{ email = $email; otp = '0000'; password = 'Gecersiz123!' } | ConvertTo-Json)

# T4-01 Dokumantasyon
foreach ($p in '/swagger-ui.html','/v3/api-docs','/identity/swagger-ui.html','/identity/v3/api-docs','/workshop/api/docs') { $r += Send 'T4-01' 'GET' $p }
# T4-02 HTTP metodlari
$r += Send 'T4-02' 'OPTIONS' '/identity/api/v2/user/dashboard' $null @{} $tok
$r += Send 'T4-02' 'OPTIONS' '/workshop/api/shop/products' $null @{} $tok
$r += Send 'T4-02' 'PATCH' '/identity/api/v2/user/dashboard' $null @{} $tok
$r += Send 'T4-02' 'PATCH' '/workshop/api/shop/products' $null @{} $tok
$r += Send 'T4-02' 'HEAD' '/community/api/v2/community/posts/recent' $null @{} $tok
# T4-03 CORS
$r += Send 'T4-03' 'GET' '/identity/api/v2/user/dashboard' $null $evil $tok
$r += Send 'T4-03' 'GET' '/workshop/api/shop/products' $null $evil $tok
$r += Send 'T4-03' 'GET' '/community/api/v2/community/posts/recent' $null $evil $tok
$r += Send 'T4-03' 'OPTIONS' '/identity/api/v2/user/dashboard' $null @{ Origin = 'https://evil.example'; 'Access-Control-Request-Method' = 'GET'; 'Access-Control-Request-Headers' = 'authorization' }
# T4-04 Hata mesajlari
$r += Send 'T4-04' 'GET' '/identity/api/v2/user/bu-yol-yok' $null @{} $tok
$r += Send 'T4-04' 'GET' '/workshop/api/shop/bu-yol-yok' $null @{} $tok
$r += Send 'T4-04' 'GET' '/community/api/v2/bu-yol-yok' $null @{} $tok
$r += Send 'T4-04' 'POST' '/identity/api/auth/login' '{"email": '
$r += Send 'T4-04' 'POST' '/workshop/api/shop/products' '{"name": ' @{} $tok
# T4-05 Header'lar
$r += Send 'T4-05' 'GET' '/'
$r += Send 'T4-05' 'GET' '/identity/api/v2/user/dashboard' $null @{} $tok
$r += Send 'T4-05' 'GET' '/workshop/api/shop/products' $null @{} $tok
$r += Send 'T4-05' 'GET' '/community/api/v2/community/posts/recent' $null @{} $tok
# T4-06 Eski surumler (her birine tek istek)
$r += Send 'T4-06' 'POST' '/identity/api/auth/v3/check-otp' $otp
$r += Send 'T4-06' 'POST' '/identity/api/auth/v2/check-otp' $otp
$r += Send 'T4-06' 'POST' '/identity/api/auth/v1/check-otp' $otp
$r += Send 'T4-06' 'GET' '/identity/api/v1/user/dashboard' $null @{} $tok
$r += Send 'T4-06' 'GET' '/identity/api/v3/user/dashboard' $null @{} $tok

$r | ConvertTo-Json -Depth 6 | Set-Content -Encoding UTF8 "$outDir\t4-results.json"
"Tamamlandi: $($r.Count) istek. Token alindi: $([bool]$tok)"
$r | ForEach-Object { "{0} {1,-7} {2,-50} {3}" -f $_.id, $_.method, $_.path, $_.status }
