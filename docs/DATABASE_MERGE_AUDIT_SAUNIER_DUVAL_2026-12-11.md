# Saunier Duval database audit — 2026-12-11

- Added 14 fault-code rows from the Saunier Duval ISOFAST F 28 E / ISOFAST F 35 E installation and operating instructions.
- Printed manual page: 30; section: Fault Finding; table: List of fault codes.
- Codes: 02, 04, 05, 06, 07, 08, 09, 10, 11, 12, 13, 14, 15, 20. Code 00 is explicitly “No fault” and was not imported as an error.
- Source: `https://bff-web.s3.eu-west-1.amazonaws.com/wp-content/uploads/20210507114235/saunier-duval-boiler-isofast.pdf`
- Scope is restricted to the two model variants in the manual. The manual warns the appliance was designed and approved for the UK market; no generalization to other Saunier Duval ranges or Iranian-market versions is made.
- Status: `verified_from_official_manual`; the fault labels are verified against the manufacturer manual. Root causes and repair procedures are not invented where the manual does not specify them.
- Version: 1.2.3+24 (Android versionCode 24).
