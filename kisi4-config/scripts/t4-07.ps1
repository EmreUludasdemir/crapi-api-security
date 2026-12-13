# T4-07 Erisilebilir endpoint ve servisler (yalnizca localhost, token GONDERILMEZ)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Net.Http
$h = New-Object System.Net.Http.HttpClientHandler; $h.AllowAutoRedirect = $false
$c = New-Object System.Net.Http.HttpClient($h); $c.Timeout = [TimeSpan]::FromSeconds(30)
function S($grp, $method, $url, $body = $null) {
  $q = New-Object System.Net.Http.HttpRequestMessage((New-Object System.Net.Http.HttpMethod($method)), $url)
  if ($null -ne $body) { $q.Content = New-Object System.Net.Http.StringContent($body, [Text.Encoding]::UTF8, 'application/json') }
  try { $r = $c.SendAsync($q).Result; $code = [int]$r.StatusCode; $ct = "$($r.Content.Headers.ContentType)"; $t = $r.Content.ReadAsStringAsync().Result } catch { $code = 0; $ct=''; $t = "HATA: $($_.Exception.InnerException.Message)" }
  if ($ct -like 'image/*') { $t = "[gorsel, $($t.Length) bayt]" }
  $t = ($t -replace '\s+', ' '); if ($t.Length -gt 160) { $t = $t.Substring(0,160) + '...' }
  [pscustomobject]@{ grup = $grp; method = $method; url = $url.Replace('http://localhost:8888',''); status = $code; type = $ct; body = $t }
}
$b = 'http://localhost:8888'; $r = @()
# A) Dokumana gore girissiz endpoint'ler: yan etkisiz (bos/gecersiz govde) istekle erisilebilirlik
$r += S 'A-girissiz' 'POST' "$b/identity/api/auth/signup" '{}'
$r += S 'A-girissiz' 'POST' "$b/identity/api/auth/login" '{}'
$r += S 'A-girissiz' 'POST' "$b/identity/api/auth/forget-password" '{"email":"olmayan-kullanici@example.com"}'
$r += S 'A-girissiz' 'POST' "$b/identity/api/auth/v4.0/user/login-with-token" '{}'
$r += S 'A-girissiz' 'POST' "$b/identity/api/auth/v2.7/user/login-with-token" '{}'
$r += S 'A-girissiz' 'GET'  "$b/workshop/api/shop/return_qr_code"
$r += S 'A-girissiz' 'GET'  "$b/workshop/api/mechanic/receive_report"
$r += S 'A-girissiz' 'POST' "$b/workshop/api/mechanic/signup" '{}'
# B) Giris gerektiren endpoint'ler: token OLMADAN
foreach ($p in '/identity/api/v2/user/dashboard','/identity/api/v2/vehicle/vehicles','/community/api/v2/community/posts/recent','/workshop/api/shop/products','/workshop/api/shop/orders/all','/workshop/api/mechanic/','/workshop/api/management/users/all') { $r += S 'B-tokensiz' 'GET' "$b$p" }
# C) Yardimci servis: Mailhog (icerik kaydedilmez, yalnizca erisim ve toplam sayi)
$m = S 'C-mailhog' 'GET' 'http://localhost:8025/api/v2/messages?limit=1'
try { $j = (Invoke-RestMethod 'http://localhost:8025/api/v2/messages?limit=1'); $m.body = "toplam e-posta: $($j.total) (icerik kaydedilmedi)" } catch {}
$r += $m
$ui = S 'C-mailhog' 'GET' 'http://localhost:8025/'; $ui.body = '[web arayuzu]'; $r += $ui
# D) Docker port yayini
$ports = docker ps --format '{{.Names}}|{{.Ports}}' | Where-Object { $_ -match '^(crapi|mailhog|mongodb|postgresdb|chromadb|api\.mypremium)' }
$out = [pscustomobject]@{ tarih = (Get-Date -Format 'yyyy-MM-dd HH:mm'); istekler = $r; docker_portlari = $ports }
$out | ConvertTo-Json -Depth 5 | Set-Content -Encoding UTF8 'C:\Users\Emre\crapi\t4-07-results.json'
$r | ForEach-Object { '{0,-11} {1,-5} {2,-50} {3} | {4}' -f $_.grup, $_.method, $_.url, $_.status, $_.body }
'--- docker portlari ---'; $ports
