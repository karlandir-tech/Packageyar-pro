# Mars (مارس) verification audit — 2026-12-11

## Finding
The existing catalogue contains eight Mars entries: CO, CS, DH, FY, GS, HS, SY, YL. Two independent repair/service pages publish the same eight-code set and substantially matching descriptions. These are secondary sources, not manufacturer documentation.

A sales/service page lists two product names: 24000 Genius and 26000 Mega Smart, but does not provide a model-specific error-code table tying the eight generic codes to either model.

A separate 2017 repair-forum post titled “کدخطاهای پکیج مارس مدل مگا اسمارت” reports a materially different code family (E0, E1, E3, E4, E5, E6, E7, E8, E9, EE, EF, EL). It is user/forum content, not an official manual. The two code families must not be merged or treated as interchangeable.

## Decision
- Preserve the existing eight records and their `community_reference` status.
- Keep their compatible model unspecified.
- Do not add the forum code list as verified error records.
- Record the two reported product names only as unverified secondary-source model names.
- Require the actual device nameplate, PCB/version identification, and matching manufacturer manual before assigning codes.

## Sources
- https://nadinservice.com/خطاهای-پکیج-مارس/
- https://karaj-package.com/mars/
- https://kiansat.tv/showthread.php?s=d74cdf78cc953de543de06096ac7d0c2&t=103111

## Scope limitation
No official Mars manufacturer manual or factory-issued error-code table was located in this review. Therefore this is a data-quality and provenance correction, not manufacturer verification of the Mars codes.
