# 5.4 Endpoint Exposure & Configuration (4. kişi – Emre)

OWASP **API8:2023 Security Misconfiguration** ve **API9:2023 Improper Inventory Management**. Testler 12 Aralık 2026'da, yerel crAPI üzerinde, bu testler için açılan ayrı bir test hesabıyla yapıldı.

## Sonuç özeti

6 testten 4'ünde toplam 5 bulgu: **2 Orta, 3 Düşük**. Dokümantasyon erişimi (T4-01) ve HTTP metod kısıtlaması (T4-02) beklendiği gibi çalıştı.

| ID | Test | Sonuç | Risk | Postman kanıtı | curl kanıtı |
| --- | --- | --- | --- | --- | --- |
| T4-01 | Dokümantasyonun girişsiz erişimi | 404 / 401 – herkese açık değil | Geçti | [T4-01](evidence/postman/T4-01.png) | [T4-01](evidence/curl/T4-01.png) |
| T4-02 | Tanımsız HTTP metodları | PATCH → 405, `Allow` listeleri doğru | Geçti | [T4-02](evidence/postman/T4-02.png) | [T4-02](evidence/curl/T4-02.png) |
| T4-03 | CORS (`Origin: https://evil.example`) | 3 serviste `Access-Control-Allow-Origin: *` | **Orta** (B1) | [T4-03](evidence/postman/T4-03.png), [T4-03b](evidence/postman/T4-03b.png) | [T4-03](evidence/curl/T4-03.png), [preflight](evidence/curl/T4-03b.png) |
| T4-04 | Hata mesajlarında bilgi sızıntısı | Stack trace yok; Spring / Python / Go mesajları görünüyor | Düşük (B4) | [T4-04](evidence/postman/T4-04.png) | [T4-04](evidence/curl/T4-04.png) |
| T4-05 | Sürüm bilgisi ve güvenlik header'ları | `Server: openresty/1.27.1.2`; header'lar servisler arasında tutarsız | Düşük (B4, B5) | [T4-05](evidence/postman/T4-05.png) | [T4-05](evidence/curl/T4-05.png) |
| T4-06 | Eski / dokümanda olmayan sürümler | `v2/check-otp` aktif; geçersiz OTP'ye 500 + e-posta yansıtma | **Orta** (B2), Düşük (B3) | [v3](evidence/postman/T4-06a-v3.png), [v2](evidence/postman/T4-06b-v2.png) | [T4-06](evidence/curl/T4-06.png) |

## Dosyalar

| Yol | İçerik |
| --- | --- |
| `postman/crAPI-T4.postman_collection.json` | 28 istek; her istekte beklenen sonucu kontrol eden Postman test script'i. Collection Runner ile tek seferde çalışır. |
| `postman/crAPI-local.postman_environment.json` | `baseUrl`, `email`, `password` (boş – kendi test hesabınızı yazın) |
| `postman/crAPI-T4-screenshots.postman_collection.json` | Ekran görüntüleri için kullanılan 9 isteklik kısa collection |
| `scripts/t4-tests.ps1` | Testlerin tamamını çalıştırıp `t4-results.json` üreten PowerShell betiği (kendine yeni bir test hesabı açar) |
| `scripts/t4-evidence.ps1` | Aynı isteklerin `curl -i` çıktısını PNG'ye çeviren betik |
| `results/t4-results.json` | Ham sonuçlar: her isteğin status kodu, header'ları, gövdesi (token'lar gizlendi) |
| `evidence/postman/` | Postman ekran görüntüleri (raporda ana kanıt) |
| `evidence/curl/` | `curl -i` ham HTTP yanıtları (ek kanıt) |

## Yeniden çalıştırma

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\t4-tests.ps1
```

Not: Betikler çıktı yolu olarak `C:\Users\Emre\crapi` kullanıyor; başka bir makinede `$outDir` / `$dir` değişkenlerini değiştirin.
