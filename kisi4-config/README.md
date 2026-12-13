# 5.4 Endpoint Exposure & Configuration (4. kişi – Emre)

OWASP **API8:2023 Security Misconfiguration** ve **API9:2023 Improper Inventory Management**. Testler 12–13 Aralık 2026'da, yerel crAPI üzerinde, bu testler için açılan ayrı bir test hesabıyla yapıldı.

## Sonuç özeti

7 testten 5'inde toplam 7 bulgu: **3 Orta, 4 Düşük**. Dokümantasyon erişimi (T4-01) ve HTTP metod kısıtlaması (T4-02) beklendiği gibi çalıştı; portlar yalnızca `127.0.0.1`'e bağlı, veritabanları dışarı kapalı.

| ID | Test | Sonuç | Risk | Postman kanıtı |
| --- | --- | --- | --- | --- |
| T4-01 | Dokümantasyonun girişsiz erişimi | 404 / 401 – herkese açık değil | Geçti | [T4-01](evidence/postman/T4-01.png) |
| T4-02 | Tanımsız HTTP metodları | PATCH → 405 + `Allow` (RFC 9110 uyumlu) | Geçti | [PATCH](evidence/postman/T4-02.png), [OPTIONS](evidence/postman/T4-02b-options.png) |
| T4-03 | CORS (`Origin: https://evil.example`) | 3 serviste `Access-Control-Allow-Origin: *` | **Orta** (B1) | [identity](evidence/postman/T4-03.png), [community](evidence/postman/T4-03b.png) |
| T4-04 | Hata mesajlarında bilgi sızıntısı | Spring / Python / Go mesajları görünüyor | Düşük (B4) | [T4-04](evidence/postman/T4-04.png) |
| T4-05 | Sürüm bilgisi ve güvenlik header'ları | `Server: openresty/1.27.1.2`; header'lar servisler arasında tutarsız | Düşük (B4, B5) | [workshop](evidence/postman/T4-05.png), [identity](evidence/postman/T4-05b-identity.png), [community](evidence/postman/T4-05c-community.png) |
| T4-06 | Eski / dokümanda olmayan sürümler | `v2/check-otp`, `v2.7/login-with-token` aktif; geçersiz OTP'ye 500 | **Orta** (B2), Düşük (B3) | [v3](evidence/postman/T4-06a-v3.png), [v2](evidence/postman/T4-06b-v2.png), [v2.7](evidence/postman/T4-07d-login-token-v2.7.png) |
| T4-07 | Erişilebilir endpoint ve servisler | Mailhog girişsiz açık; `forget-password` kullanıcı varlığını ele veriyor; 6/7 girişli endpoint token'sız 401 | **Orta** (B6), Düşük (B7) | [Mailhog](evidence/postman/T4-07a-mailhog.png), [forget-password](evidence/postman/T4-07b-forget-password.png), [Spring detayı](evidence/postman/T4-07c-spring-detay.png), [dashboard token'sız](evidence/postman/T4-07e-dashboard-tokensiz.png), [products token'sız](evidence/postman/T4-07f-products-tokensiz.png) |

**1. kişi için not:** `/identity/api/v2/user/dashboard` token'sız istekte 401 yerine 404 "Given Email is not registered!" dönüyor ([kanıt](evidence/postman/T4-07e-dashboard-tokensiz.png)).

## Dosyalar

| Yol | İçerik |
| --- | --- |
| `postman/crAPI-T4.postman_collection.json` | T4-01–T4-06 için 28 istek; her istekte beklenen sonucu kontrol eden test script'i. Collection Runner ile tek seferde çalışır. |
| `postman/crAPI-T4-ek-kanitlar.postman_collection.json` | T4-02 OPTIONS, T4-05 servis karşılaştırması ve T4-07 istekleri |
| `postman/crAPI-T4-screenshots.postman_collection.json` | Ekran görüntüleri için kullanılan kısa collection |
| `postman/crAPI-local.postman_environment.json` | `baseUrl`, `email`, `password` (boş – kendi test hesabınızı yazın) |
| `scripts/t4-tests.ps1` | T4-01–T4-06'yı çalıştırıp `t4-results.json` üretir (kendine yeni test hesabı açar) |
| `scripts/t4-07.ps1` | T4-07'yi çalıştırıp `t4-07-results.json` üretir (token göndermez, Mailhog içeriğini kaydetmez) |
| `scripts/t4-evidence.ps1` | İsteklerin `curl -i` çıktısını PNG'ye çevirir |
| `scripts/postman-ekran-goruntusu.ps1` | Postman penceresinin ekran görüntüsünü alır |
| `results/` | Ham sonuçlar (token'lar gizlendi) |
| `evidence/postman/` | 17 Postman ekran görüntüsü (raporda ana kanıt) |
| `evidence/curl/` | `curl -i` ham HTTP yanıtları (ek kanıt) |

## Yeniden çalıştırma

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\t4-tests.ps1
powershell -ExecutionPolicy Bypass -File .\scripts\t4-07.ps1
```

Not: Betikler çıktı yolu olarak `C:\Users\Emre\crapi` kullanıyor; başka bir makinede ilgili yol değişkenlerini değiştirin.
