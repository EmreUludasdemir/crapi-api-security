# Ortak test ortamı kurulumu (Windows)

Gereken: Docker Desktop çalışıyor olmalı, Postman kurulu olmalı.

```powershell
cd $HOME; mkdir crapi; cd crapi
curl.exe -L -o crapi.zip https://github.com/OWASP/crAPI/archive/refs/heads/main.zip
tar -xf .\crapi.zip
cd crAPI-main\deploy\docker
docker logout
$env:COMPOSE_PARALLEL_LIMIT=1
docker compose pull
docker compose -f docker-compose.yml --compatibility up -d
docker ps
```

- Uygulama: http://localhost:8888 — **Sign Up** ile `@example.com` uzantılı bir test hesabı açın (gerçek e-posta/telefon kullanmayın).
- E-postalar (araç VIN/PIN vb.): http://localhost:8025 (Mailhog)
- Endpoint listesi: `crAPI-main\openapi-spec\crapi-openapi-spec.json` → Postman'de **Import**.
- Durdurmak için: `docker compose -f docker-compose.yml --compatibility down`

## Sık karşılaşılan hatalar

| Hata | Neden | Çözüm |
| --- | --- | --- |
| `Failed to open the file crapi.zip: Permission denied` | Komut `C:\WINDOWS\System32` içinde çalıştırıldı | Önce `cd $HOME` |
| `authentication required - incorrect username or password` (pull sırasında) | Eski Docker Hub girişi ya da yavaş bağlantıda 15 dk'lık indirme izninin dolması | `docker logout` ve `$env:COMPOSE_PARALLEL_LIMIT=1` ile tekrar `docker compose pull` (kaldığı yerden devam eder) |
| Sayfa açılmıyor | Servisler henüz ayağa kalkmadı | 1–2 dakika bekleyin, `docker ps` ile hepsinin `healthy` olduğuna bakın |
