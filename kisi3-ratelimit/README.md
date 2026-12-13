# 5.3 Rate Limiting & Abuse (3. kişi)

OWASP: API4 Unrestricted Resource Consumption, API6

**Yapılacak testler:** Login ve ilgili endpoint'lerde art arda istek, HTTP 429 ve response süreleri (düşük yoğunlukta). Not: eski v2/check-otp sürümü hâlâ açık (B2), rate limit davranışına bakılmalı.

| ID | Test | Sonuç | Risk | Kanıt |
| --- | --- | --- | --- | --- |
| T3-01 |  |  |  | [T3-01](evidence/T3-01.png) |

- Postman collection'ını `postman/` klasörüne koy (şifre ve token olmadan dışa aktar).
- Ekran görüntülerini `evidence/` klasörüne `T3-01.png` formatında koy.
- Bulguları rapordaki ortak tabloya B6'dan itibaren ekle.
