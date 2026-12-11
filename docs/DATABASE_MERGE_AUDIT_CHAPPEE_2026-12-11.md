# PackageYar PRO — Chappée database audit

Date: 2026-12-11  
Version: 1.2.5+26

## Scope and source

Reviewed all eight pre-existing Chappée records in `assets/database/error_codes.fa.json`. Their source was an extracted third-party APK and they combined digital E-codes with analog numeric codes under a generic model label. The descriptions did not match the manufacturer's own table.

Primary source: Chappée official user and installer manual, **24 BLUE CF / 24 BLUE VMC**, section 9, printed page 8:  
https://www.chappee.com/content/download/161891/file/Notice%20d%27utilisation%20LUNA%2BST%2BBLUE_.pdf#page=8

## Corrections made

All eight existing E-code rows were rewritten from the official table, scoped strictly to `24 BLUE CF` and `24 BLUE VMC`; analog numeric mappings were removed because this manual does not document them. Four additional codes present in the official table but absent from the old database (E04, E97, E98, E99) were added, giving complete coverage of all twelve codes listed in this manual.

| Code | Official description (Persian) |
|---|---|
| E01 | اختلال در تأمین گاز |
| E02 | فعال‌شدن ترموستات ایمنی |
| E03 | فعال‌شدن ترموستات دود یا پرشرسوئیچ دود |
| E04 | خطای ایمنی به‌دلیل قطع بسیار مکرر سیگنال شعله |
| E05 | خرابی حسگر NTC مدار گرمایش |
| E06 | خرابی حسگر NTC آب گرم مصرفی |
| E10 | فشار ناکافی آب مدار |
| E25 | عبور دمای دیگ از حد بیشینه؛ احتمال گیرپاژ پمپ در دفترچه ذکر شده است |
| E35 | اختلال در تشخیص حضور شعله |
| E97 | اختلال فرکانس برق ورودی |
| E98 | خطای داخلی برد الکترونیکی |
| E99 | خطای داخلی برد الکترونیکی |

Only user-level actions actually stated in the manual were carried across (R reset for E01/E02/E35, pressure check for E10, and authorized service referral for the other listed faults). No gas-valve adjustment or unsupported repair procedure was added.

## Model limits

The eight records are valid only for Chappée 24 BLUE CF / 24 BLUE VMC as identified in the source. The prior APK's generic analog code mappings are not validated by this manual and were not retained as supported mappings. Other Chappée families require their own manuals before codes can be added or generalized.

## Integrity

- Total error-code records: 1,525 (four newly added official Chappée codes).
- Existing unresolved entries retained: 5.
- Eight existing records were corrected and model-scoped; four additional official table codes were added.
- Native Android JSON copies synchronized.
- Database validator extended to enforce the official Chappée source and model scope.
