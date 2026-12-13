# crAPI API Security – MEF Üniversitesi Cyber Project

OWASP crAPI (completely ridiculous API) üzerinde, OWASP API Security Top 10 (2023) maddelerine göre yapılan API güvenlik testlerinin kanıt deposu. Rapor metni Google Docs'ta; bu repo rapordaki **11. Appendix** bölümüne karşılık gelir: Postman collection'ları, ekran görüntüleri, betikler ve ham sonuçlar.

> Tüm testler yalnızca yerel Docker ortamında (`http://localhost:8888`), kasıtlı olarak açıklı bırakılmış crAPI üzerinde yapıldı. Hiçbir gerçek sisteme istek gönderilmedi.

## Ekip ve klasörler

| Klasör | Konu | OWASP | Sorumlu | Durum |
| --- | --- | --- | --- | --- |
| [`kisi1-auth/`](kisi1-auth/) | Authentication & Authorization | API1, API2, API5 | 1. kişi | Bekleniyor |
| [`kisi2-data/`](kisi2-data/) | Data Exposure & Input Validation | API3 | 2. kişi | Bekleniyor |
| [`kisi3-ratelimit/`](kisi3-ratelimit/) | Rate Limiting & Abuse | API4, API6 | 3. kişi | Bekleniyor |
| [`kisi4-config/`](kisi4-config/) | Endpoint Exposure & Configuration | API8, API9 | Emre | Tamamlandı |
| [`kurulum/`](kurulum/) | Ortak test ortamı kurulumu | – | Ortak | Hazır |

## Her kişinin klasör yapısı

```
kisiX-.../
├── README.md        # test listesi ve bulguların kısa özeti
├── postman/         # Postman collection (.json) – şifre/token İÇERMEYECEK
├── evidence/        # ekran görüntüleri: TX-01.png, TX-02.png ...
├── scripts/         # varsa otomasyon betikleri (opsiyonel)
└── results/         # varsa ham sonuçlar (opsiyonel)
```

## Kurallar

- Test ID'leri: 1. kişi `T1-01`, 2. kişi `T2-01`, 3. kişi `T3-01`, 4. kişi `T4-01` ...
- Ekran görüntüsü adı test ID'si ile aynı olsun: `T1-03.png`.
- **Şifre, token ya da kişisel bilgi commit'lemeyin.** Postman'den dışa aktarırken environment'taki şifre alanını boş bırakın. Ekran görüntülerinde gerçek telefon numarası, e-posta vb. varsa karartın.
- Her kişi yalnızca kendi klasörünü değiştirir; ortak dosyalar (bu README, `kurulum/`) için grupta haber verin.

## Ortak bulgu tablosu

Bulgular rapordaki 6. bölümde tek tabloda toplanıyor. 4. kişinin bulguları B1–B7; diğerleri B8'den devam eder.

| # | Bulgu | Test | OWASP | Risk |
| --- | --- | --- | --- | --- |
| B1 | Her origin'e açık CORS (`Access-Control-Allow-Origin: *`) | T4-03 | API8 | Orta |
| B2 | Eski API sürümleri aktif (`v2/check-otp`, `v2.7/login-with-token`) | T4-06 | API9 | Orta |
| B3 | Geçersiz OTP'ye 500 hatası ve e-postanın yansıtılması | T4-06 | API8 | Düşük |
| B4 | `Server` header'ı ve hata mesajlarıyla sürüm/altyapı sızıntısı | T4-04, T4-05 | API8 | Düşük |
| B5 | Güvenlik header'ları servisler arasında tutarsız | T4-05 | API8 | Düşük |
| B6 | Mailhog (`:8025`) kimlik doğrulamasız erişilebilir | T4-07 | API9, API8 | Orta |
| B7 | `forget-password` hata mesajıyla kullanıcı varlığı ifşası | T4-07 | API8 | Düşük |

## Kaynaklar

- [OWASP API Security Top 10 – 2023](https://owasp.org/API-Security/editions/2023/en/0x11-t10/)
- [OWASP crAPI](https://github.com/OWASP/crAPI)
