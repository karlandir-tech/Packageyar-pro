# Vaillant database audit — 2026-12-11

## Scope
- Updated the existing Vaillant brand record with the exact ecoTEC model family already referenced by the error database.
- Confirmed 30 existing Vaillant error records reference exactly these 11 models: ecoTEC plus 612, 615, 618, 624, 630, 637, 824, 831, 837; ecoTEC pro 24 and 28.
- No error codes were invented, broadened, or reassigned.
- Existing model-specific error records and their source/status fields were preserved unchanged.
- Explicitly excluded turboTEC, atmoTEC, ecoFIT and later/different ecoTEC generations from these 30 records.

## Source review
- Vaillant official product page confirms the ecoTEC plus 612/615/618/624/630/637 system-boiler family and provides manufacturer product specifications: https://professional.vaillant.co.uk/for-installers/products/ecotec-plus-612-615-618-624-630-and-637-discontinued-3584.html
- Vaillant official fault-code guidance: https://www.vaillant.co.uk/service/boiler-fault-codes/
- The existing 30-record model scope is retained from the ecoTEC plus/pro installation and servicing manual, table 8.4, printed pages 46–47. The manual is hosted on a third-party archive; therefore the audit does not claim that the archive URL is the manufacturer's current hosting.

## Validation
- Canonical database synchronized to Android asset copies.
- Version: 1.3.25+56 (versionCode 56).
