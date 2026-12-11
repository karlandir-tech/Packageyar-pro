# Polar database review — v58 (2026-12-11)

- Starting point: PackageYar PRO v57 Valtro.
- Brand scope: POLAR Lucky Star and Ocean Star; kept as distinct compatible-model values.
- Reconciled eight existing Polar records against separate secondary model lists.
- Lucky Star list includes E0 (inlet cold-water sensor), E1 (heating-loop low pressure / pump / diaphragm or microswitch), E2 (flame), E3 (heating NTC), E4 (DHW NTC), E6 (flue), E7 (overheat), EE (PCB microswitch selection).
- Ocean Star list explicitly lists E1, E2, E3, E4, E6, E7; E0 and EE were not assigned to Ocean Star because they are absent from its separate list.
- No official manufacturer manual was located. All Polar records remain `needs_review`; do not present as factory-confirmed.
- Important correction: existing APK-extracted descriptions had code/meaning misalignment; corrected to match model-specific secondary lists.
- Sources: https://atkh.blogfa.com/post/88/ ; https://atkh.blogfa.com/post/89/ ; https://groupiranservice.com/تمام-ارورها-و-کد-خطاهای-پکیج-تمام-برندها/
- Android JSON assets synchronized from canonical assets/database files.
- Version: 1.3.21+52 (Android versionCode 52).
