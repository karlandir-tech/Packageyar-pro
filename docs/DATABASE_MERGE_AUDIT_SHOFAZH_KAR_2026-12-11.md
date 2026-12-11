# PackageYar PRO — Shofazhkar database audit

Date: 2026-12-11  
Version: 1.2.6+27

## Existing records reviewed

Reviewed all 23 Shofazhkar rows in the v32 database. They came from the extracted APK and were assigned only generic model labels: “الگانت و کامفورت” or “فلورنس”. The source does not identify board revision or exact model generation. The original descriptions and source text were preserved; no record was deleted or silently rewritten.

## Model documentation

Published installation-manual pages identify these FH2 model ranges:
- Comfort: 20FH2, 24FH2, 28FH2, 32FH2, 40FH2.
- Elegante: 24FH2, 28FH2.

Sources:
- https://shofazh.com/catalogs/chauffagekar-comfort-installation-manual/
- https://shofazh.com/catalogs/chauffagekar-elegance-installation-manual/

The accessible manual-page content documents installation, connections, commissioning, maintenance and safety, but does not expose a model-specific error-code table that can validate the extracted APK rows. Therefore no APK code was assigned to FH2 models.

## Conflicts found in secondary references

The 23 extracted rows cover E0, E1, E3–E9, EC, EE, EF, four descriptive/non-code rows, and numeric/Floranc codes including -5, 01, 02, 03, 10, 31, 35 and 39.

Two secondary sources were compared:
- https://tasisatpakeijesfahan.blogfa.com/?p=2
- https://iran-dama.com/%DA%A9%D8%AF-%D8%AE%D8%B7%D8%A7%D9%87%D8%A7%DB%8C-%D9%BE%DA%A9%DB%8C%D8%AC-%D8%B4%D9%88%D9%81%D8%A7%DA%98-%DA%A9%D8%A7%D8%B1/

They do not agree with the APK for several meanings. For example, the extracted APK maps E0 to ignition failure while a newer secondary table maps E0 to low water pressure. The numeric Floranc codes are also offset/differently described across sources (e.g. 01/1, 02/2, 03/3, 10, 31, 35 and 39). The sources also mix different generations and broad family labels.

## Disposition

- All 23 rows remain in the database but are explicitly marked `needs_review`.
- All are classified as community/extracted references, not manufacturer-verified.
- Exact FH2 model names were added to the catalogue from the published installation manuals; no fault codes were generalized to them.
- Older Elegante FX1/FX2 and Floranc code tables remain separate research leads; no automatic merging was performed.
- Caprice codes were not copied from Elegante because no Caprice-specific table was verified.
- Validator rules now prevent Shofazhkar rows from being promoted without conflict disclosure and model-specific evidence.

## Integrity

- Total error-code records: 1,525 (unchanged; 23 Shofazhkar rows reviewed, not duplicated).
- Shofazhkar rows: 23, all `needs_review`.
- Existing unresolved entries preserved: 5.
- Native Android JSON copies synchronized.
- Duplicate-key and database validation performed after update.
