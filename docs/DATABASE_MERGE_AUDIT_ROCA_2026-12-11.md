# Roca database audit – 2026-12-11

## Official source reviewed
- ROCA VICTORIA 20 / 20-20 / 20 F / 20-20 F / 20-20 T / 20-20 c / 20-20 Fc, Operating, Cleaning and Maintenance Instructions, document N-6837-5-0905-CE, fault-code section (printed page 5).
- Source: https://manualzz.com/doc/en/25377959/roca-victoria-20--victoria-20-20--victoria-20-f--victoria...

## Changes
- Added the documented LED combinations `40-80-90` (burner fails to light due to lack of gas) and `50-60-90` (overheat thermostat open; air in circuit or blocked pump possible).
- Corrected legacy extracted mappings `60-70-90` and `40-50-60-70-90` to the manual descriptions (lack of gas; flue evacuation control activated by backflow/irregular flue outlet).
- Restricted all four official records to the exact Victoria 20 family variants named in the manual. These are LED combinations, not numeric digital display codes.

## Preserved without guessing
- Laura and Roca Plus legacy entries remain `needs_review`; no matching model-specific manual was validated in this pass.
- Other Victoria LED combinations from the old APK remain `needs_review` because the reviewed user manual only confirms the four combinations listed above.
- No unrelated Roca model or code family was inferred from the CCE-205 manual, which covers GAVINA GTI / GTI-F CONFORT heating units rather than the wall-mounted Victoria family.
