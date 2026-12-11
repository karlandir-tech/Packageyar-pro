# Istanbul database audit — 2026-12-11

## Scope reviewed
- Existing extracted error rows were inspected for the two catalogue labels `مدل E` and `مدل معمولی`.
- Product catalogue evidence identifies Istanbul BEE24 (24 kW), BEE28 (28 kW), BEE32 (32 kW), and condensing Diamond35 (35 kW). These commercial model names were added to the brand catalogue only.
- No error codes were promoted to verified status and no new error mappings were invented.

## Conflict / limitation
Secondary repair pages publish differing error tables. One table lists E01–E06, E22, E40, E72 and E76; the extracted APK's `مدل E` table groups E04/E05/E06 and E08/E12/E21 with different descriptions. The extracted `مدل معمولی` table has a separate E01–E06/E22/E40/E72/E76/E77/E78 set. These cannot safely be merged or generalized to BEE/Diamond models without the matching manufacturer service manual and control-board revision.

## Decision
- Preserve all existing Istanbul rows as `needs_review`.
- Keep model E and generic/ordinary model scope as extracted, without claiming equivalence to BEE or Diamond.
- Add BEE24, BEE28, BEE32, and Diamond35 as catalogue model identifiers only.
- No existing rows deleted; no duplicate keys introduced.

## References
- Product catalogue excerpt, Istanbul model page: https://cdnc.heyzine.com/files/uploaded/v3/f91aadcc362b86091bc8b062610103e2e01d52a5.pdf#page=122
- Secondary error table: https://drpackage.ir/istanbul/
- Secondary error table: https://karaj-package.com/istanbul/
