#!/usr/bin/env python3
"""Validate the bundled PackageYar offline JSON catalogues before Flutter build."""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DB = ROOT / "assets" / "database"


def read_json(name):
    path = DB / name
    with path.open(encoding="utf-8") as handle:
        return json.load(handle)


def require(condition, message):
    if not condition:
        raise SystemExit(f"DATABASE VALIDATION FAILED: {message}")


errors = read_json("error_codes.fa.json")
require(isinstance(errors, dict), "error database root must be an object")
rows = errors.get("entries")
require(isinstance(rows, list) and rows, "error database entries must be a non-empty array")
required = ("brand", "code", "summary", "safe_checks", "safety", "status")
seen = set()
seen_keys = set()
def normalize_text(value):
    text = str(value or "").lower()
    persian = "۰۱۲۳۴۵۶۷۸۹"
    arabic = "٠١٢٣٤٥٦٧٨٩"
    latin = "0123456789"
    for i in range(10):
        text = text.replace(persian[i], latin[i]).replace(arabic[i], latin[i])
    return text.replace("ي", "ی").replace("ك", "ک").replace("‌", "").strip()

def normalize_code(value):
    # Keep punctuation: codes such as LC and -LC- can be distinct.
    return "".join(normalize_text(value).split())

for index, row in enumerate(rows):
    require(isinstance(row, dict), f"error entry {index} must be an object")
    for key in required:
        require(key in row and row.get(key) is not None, f"error entry {index} is missing {key}")
    require(bool(row.get("brand")) and bool(row.get("code")) and bool(row.get("summary")), f"error entry {index} needs brand, code and summary")
    require(bool(row.get("source") or row.get("source_url")), f"error entry {index} needs source or source_url")
    require(isinstance(row.get("safe_checks"), list), f"error entry {index} safe_checks must be an array")
    require(isinstance(row.get("possible_causes", []), list), f"error entry {index} possible_causes must be an array")
    models = row.get("compatible_models", row.get("models", []))
    require(isinstance(models, list), f"error entry {index} models must be an array")
    identity = (row["brand"], row["code"], tuple(models), row.get("source", ""))
    key = (normalize_text(row["brand"]), normalize_code(row["code"]),
           tuple(sorted(normalize_text(model) for model in models)))
    require(identity not in seen, f"duplicate error entry at index {index}: {identity[:2]}")
    require(key not in seen_keys, f"duplicate normalized brand/model/code key at index {index}: {key[:2]}")
    require(row.get("status") in {"verified", "verified_from_official_manual", "needs_review", "community_reference"}, f"error entry {index} has unknown status")
    if row.get("brand") == "بوتان":
        require(row.get("status") != "needs_review", f"Botan entry {index} must be classified as official-manual or community reference")
        require(row.get("provenance_type") in {"official_manual", "community_reference"}, f"Botan entry {index} is missing provenance classification")
        require(bool(row.get("provenance_note")), f"Botan entry {index} is missing provenance disclosure")
    if row.get("brand") == "ایران رادیاتور":
        require(row.get("status") != "needs_review", f"Iran Radiator entry {index} must be classified as official-manual or community reference")
        require(row.get("provenance_type") in {"official_manual", "community_reference"}, f"Iran Radiator entry {index} is missing provenance classification")
        require(bool(row.get("provenance_note")), f"Iran Radiator entry {index} is missing provenance disclosure")
    if row.get("brand") == "لورچ":
        require(row.get("status") == "community_reference", f"Lorch entry {index} must remain a community reference until an official manual is verified")
        require(row.get("provenance_type") == "community_reference", f"Lorch entry {index} is missing community provenance classification")
        require(bool(row.get("provenance_note")), f"Lorch entry {index} is missing provenance disclosure")
    if row.get("brand") == "ایساتیس":
        require(row.get("status") == "community_reference", f"Isatis entry {index} must remain a community reference until an official manual is verified")
        require(row.get("provenance_type") == "community_reference", f"Isatis entry {index} is missing community provenance classification")
        require(bool(row.get("provenance_note")), f"Isatis entry {index} is missing provenance disclosure")
    if row.get("brand") == "آماتیس":
        require(row.get("status") in {"verified_from_official_manual", "community_reference"}, f"Amatis entry {index} must be official-manual or community reference")
        require(row.get("provenance_type") in {"official_manual", "community_reference"}, f"Amatis entry {index} is missing provenance classification")
        require(bool(row.get("provenance_note")), f"Amatis entry {index} is missing provenance disclosure")
    if row.get("brand") == "آلزان":
        if row.get("compatible_models") == ["مدل SGM24SF2"] and row.get("status") == "verified_from_official_manual":
            require(row.get("provenance_type") == "official_manual", f"Alzan SGM24SF2 entry {index} is missing official-manual provenance")
            require(bool(row.get("source_url")) and "bazarganinorouzi.com" in row.get("source_url", ""), f"Alzan SGM24SF2 entry {index} must cite the mirrored factory-marked manual")
            require(bool(row.get("provenance_note")) and "فقط مدل SGM24SF2" in row.get("provenance_note", ""), f"Alzan SGM24SF2 entry {index} is missing model-scope disclosure")
        else:
            require(row.get("status") == "community_reference", f"Alzan non-SGM24SF2 entry {index} must remain a community reference")
            require(row.get("provenance_type") == "community_reference", f"Alzan entry {index} is missing community provenance classification")
            require(bool(row.get("provenance_note")), f"Alzan entry {index} is missing community provenance disclosure")
    if row.get("brand") == "ایرفل":
        require(row.get("status") == "verified_from_official_manual", f"Airfel entry {index} must be tied to the official Digifel Premix manual")
        require(row.get("provenance_type") == "official_manual", f"Airfel entry {index} is missing official provenance")
        require(bool(row.get("provenance_note")), f"Airfel entry {index} is missing model-scope disclosure")
    if row.get("brand") == "تاچی":
        models = row.get("compatible_models", [])
        if row.get("status") == "community_reference":
            require(row.get("provenance_type") == "community_reference", f"Tachi community entry {index} is missing provenance classification")
            require(bool(row.get("provenance_note")) and "غیررسمی" in row.get("provenance_note", ""), f"Tachi entry {index} is missing non-official source disclosure")
            require(models in (["نوعA"], ["نوع B"]), f"Tachi community entry {index} exceeds reviewed Type A/B scope")
        elif models == ["نوع CوDوECO"]:
            require(row.get("status") == "needs_review", f"Tachi Type C/D/ECO entry {index} must remain unresolved until source conflict is resolved")
    if row.get("brand") == "بوش" and "2018/03" in row.get("provenance_note", ""):
        require(row.get("status") == "verified_from_official_manual", f"Bosch 2018 Gaz entry {index} must be official-manual sourced")
        require(row.get("provenance_type") == "official_manual", f"Bosch 2018 Gaz entry {index} is missing official provenance")
        require("WBN 6000-30-H-E-N/L-S2400" in " ".join(row.get("compatible_models", [])), f"Bosch entry {index} exceeds the verified Gaz 6000 W model scope")
    if row.get("brand") == "بایماک":
        require(row.get("status") == "verified_from_official_manual", f"Baymak entry {index} must be official-manual sourced")
        require(row.get("provenance_type") == "official_manual", f"Baymak entry {index} is missing official provenance")
        require(bool(row.get("provenance_note")) and "LUNATEC 24-30-35" in row.get("provenance_note", ""), f"Baymak entry {index} is missing model-scope disclosure")
    if row.get("brand") == "باکسی":
        require(row.get("status") in {"verified", "community_reference"}, f"Baxi entry {index} must be official support-page or community sourced")
        require(row.get("provenance_type") in {"official_support_page", "community_reference"}, f"Baxi entry {index} is missing provenance classification")
        require(bool(row.get("provenance_note")), f"Baxi entry {index} is missing provenance disclosure")
    if row.get("brand") == "ایمرگاز":
        require(row.get("status") == "verified_from_official_manual", f"Immergas entry {index} must be official-manual sourced")
        require(row.get("provenance_type") == "official_manual", f"Immergas entry {index} is missing official provenance")
        require(bool(row.get("provenance_note")) and "VICTRIX TERA 24-28" in row.get("provenance_note", ""), f"Immergas entry {index} is missing model-scope disclosure")
    if row.get("brand") == "فرولی":
        require(row.get("status") == "needs_review", f"Ferroli entry {index} must remain unresolved until APK/manual code conflicts are resolved")
        require(row.get("provenance_type") == "community_reference", f"Ferroli entry {index} is missing extracted-source provenance")
        require(bool(row.get("provenance_note")) and "اختلاف" in row.get("provenance_note", ""), f"Ferroli entry {index} is missing conflict disclosure")
        require(bool(row.get("external_reference_urls")), f"Ferroli entry {index} is missing comparison references")
    if row.get("brand") == "شوفاژکار":
        require(row.get("status") == "needs_review", f"Shofazhkar entry {index} must remain unresolved until model-specific conflicts are resolved")
        require(row.get("provenance_type") == "community_reference", f"Shofazhkar entry {index} is missing community provenance")
        require(bool(row.get("provenance_note")) and "تعارض" in row.get("provenance_note", ""), f"Shofazhkar entry {index} is missing conflict disclosure")
        require(bool(row.get("external_reference_urls")), f"Shofazhkar entry {index} is missing comparison references")
    if row.get("brand") == "شاپه":
        require(row.get("status") == "verified_from_official_manual", f"Chappee entry {index} must be verified against the official 24 BLUE manual")
        require(row.get("provenance_type") == "official_manual", f"Chappee entry {index} is missing official provenance")
        require(row.get("compatible_models") == ["24 BLUE CF", "24 BLUE VMC"], f"Chappee entry {index} exceeds the official 24 BLUE model scope")
        require("chappee.com" in row.get("source_url", ""), f"Chappee entry {index} must cite the official manufacturer manual")
        require(bool(row.get("provenance_note")), f"Chappee entry {index} is missing model-scope disclosure")
    if row.get("brand") == "آریستون":
        require(row.get("status") in {"verified_from_official_manual", "community_reference"}, f"Ariston entry {index} must be official-manual or community reference")
        require(row.get("provenance_type") in {"official_manual", "community_reference"}, f"Ariston entry {index} is missing provenance classification")
        require(bool(row.get("provenance_note")), f"Ariston entry {index} is missing provenance disclosure")
    seen.add(identity)
    seen_keys.add(key)

unresolved = errors.get("unresolved_entries", [])
require(isinstance(unresolved, list), "unresolved_entries must be an array")
for index, row in enumerate(unresolved):
    require(bool(row.get("brand")) and bool(row.get("code")) and row.get("status") == "needs_review", f"unresolved entry {index} is malformed")

alzan_official = [r for r in rows if r.get("brand") == "آلزان" and r.get("status") == "verified_from_official_manual"]
require(len(alzan_official) == 12, "Alzan must contain exactly 12 SGM24SF2 codes verified from the factory-marked manual")
require({r.get("code") for r in alzan_official} == {"E01","E02","E03","E04","E05","E06","E22","E40","E72","E76","E77","E78"}, "Alzan official SGM24SF2 code set differs from the manual")
for index, row in enumerate(alzan_official):
    require(row.get("compatible_models") == ["مدل SGM24SF2"], f"Alzan official entry {index} exceeds SGM24SF2 scope")
    require(row.get("provenance_type") == "official_manual", f"Alzan official entry {index} is missing official provenance")
alzan_legacy = [r for r in unresolved if r.get("brand") == "آلزان" and r.get("code") == "E78"]
require(len(alzan_legacy) == 1 and "تعارض" in alzan_legacy[0].get("reason", ""), "Alzan legacy E78 conflict must remain preserved as unresolved")

# Butane Perla Pro RSi scope audit: exact official table only; ambiguous legacy records stay unresolved.
perla_codes = [r for r in rows if r.get("brand") == "بوتان" and any(m in {"Perla Pro 24RSi", "Perla Pro 28RSi", "Perla Pro 32RSi", "Perla Pro 42RSi"} for m in r.get("compatible_models", []))]
require(len(perla_codes) == 7, "Perla Pro RSi must contain exactly seven official-manual codes")
require({r.get("code") for r in perla_codes} == {"E01", "E02", "E03", "E04", "E06", "E07", "E11"}, "Perla Pro RSi code set differs from official manual")
for index, row in enumerate(perla_codes):
    require(row.get("status") == "verified_from_official_manual", f"Perla Pro RSi entry {index} is not official-manual verified")
    require(set(row.get("compatible_models", [])) == {"Perla Pro 24RSi", "Perla Pro 28RSi", "Perla Pro 32RSi", "Perla Pro 42RSi"}, f"Perla Pro RSi entry {index} exceeds model scope")
    require("butane-perla-pro-rsi-manual.pdf" in row.get("source_url", ""), f"Perla Pro RSi entry {index} is missing its manual URL")
# Benessere Pro: official manual table on printed page 20 overrides conflicting APK-extracted rows.
benessere_model = "بنسره پرو Benessere pro"
benessere = [r for r in rows if r.get("brand") == "بوتان" and r.get("compatible_models") == [benessere_model] and r.get("status") == "verified_from_official_manual"]
benessere_codes = {"10", "11", "20", "22", "40", "41", "42", "50-59", "60", "71", "77"}
require(len(benessere) == 11, "Benessere Pro must contain exactly 11 official-manual code rows")
require({r.get("code") for r in benessere} == benessere_codes, "Benessere Pro code set differs from printed page 20")
for index, row in enumerate(benessere):
    require(row.get("status") == "verified_from_official_manual", f"Benessere Pro entry {index} is not official-manual verified")
    require(row.get("provenance_type") == "official_manual", f"Benessere Pro entry {index} is missing official provenance")
    require("Benessere-Pro.pdf" in row.get("source_url", ""), f"Benessere Pro entry {index} is missing its manual URL")
benessere_legacy = [r for r in unresolved if r.get("brand") == "بوتان" and r.get("model") == benessere_model]
require(len(benessere_legacy) == 14, "All 14 conflicting Benessere Pro APK rows must remain preserved unresolved")
require(all(isinstance(r.get("original_entry"), dict) for r in benessere_legacy), "Benessere Pro legacy rows must preserve original_entry")
# Perla 24i and Perla Pro i are distinct secondary-source scopes; never merge with RSi.
for perla_model, expected_url in (("Perla 24i", "butaneiran.com/butane-perla-24i-errors.html"), ("Perla Pro i", "tbdtco.com/butane-package-error-codes/")):
    scoped = [r for r in rows if r.get("brand") == "بوتان" and r.get("compatible_models") == [perla_model]]
    require(len(scoped) == 7, f"{perla_model} must contain exactly seven secondary-reference codes")
    require({r.get("code") for r in scoped} == {"E01", "E02", "E03", "E04", "E06", "E07", "E11"}, f"{perla_model} code set differs from reviewed secondary reference")
    for index, row in enumerate(scoped):
        require(row.get("status") == "community_reference" and row.get("provenance_type") == "community_reference", f"{perla_model} entry {index} must remain a community reference")
        require(expected_url in row.get("source_url", ""), f"{perla_model} entry {index} has wrong source URL")
        require("تأیید رسمی" in row.get("provenance_note", ""), f"{perla_model} entry {index} is missing official-verification limitation")
perla_ambiguous = [r for r in unresolved if r.get("brand") == "بوتان" and r.get("model") == "پرلا و پرلا پرو perla&perla pro"]
require(len(perla_ambiguous) == 9, "Nine ambiguous Perla/Perla Pro legacy rows must be preserved unresolved")
require({r.get("code") for r in perla_ambiguous} == {"E01", "E02", "E03", "E04", "E06", "E07", "E11", "ADJ", "دما+چشمک زن"}, "Ambiguous Perla/Perla Pro unresolved set differs from reviewed legacy set")
require(all(isinstance(r.get("original_entry"), dict) for r in perla_ambiguous), "Ambiguous Perla/Perla Pro source rows must be preserved in original_entry")

brands = read_json("brands_models.fa.json")
brand_rows = brands.get("brands") if isinstance(brands, dict) else None
require(isinstance(brand_rows, list) and brand_rows, "brand catalogue must be a non-empty array")
falke_catalogue = next((b for b in brand_rows if b.get("name") == "فالکه"), None)
require(falke_catalogue is not None and falke_catalogue.get("models") == [], "Falke models must remain unassigned until a model-specific manual is verified")
falke_error_rows = [r for r in rows if r.get("brand") == "فالکه"]
require(len(falke_error_rows) == 0, "Falke error codes must not be promoted without resolving B&P/Honeywell board conflicts")
falke_guides = [g for g in read_json("repair_guides.fa.json").get("guides", []) if g.get("title") == "فالکه" and g.get("category") == "کدخطا"]
require(len(falke_guides) == 1 and falke_guides[0].get("status") == "needs_review", "Falke extracted code guide must retain needs_review status")

mars_catalogue = next((b for b in brand_rows if b.get("name") == "مارس"), None)
require(mars_catalogue is not None and len(mars_catalogue.get("models", [])) == 1 and "مدل دقیق" in mars_catalogue.get("models", [""])[0], "Mars model scope must remain unspecified beyond secondary-source generic scope")
mars_rows = [r for r in rows if r.get("brand") == "مارس"]
require(len(mars_rows) == 8, "Mars must contain exactly eight secondary-source code references")
require({r.get("code") for r in mars_rows} == {"YL", "FY", "DH", "CO", "GS", "SY", "CS", "HS"}, "Mars code set differs from the reviewed secondary-source set")
for index, row in enumerate(mars_rows):
    require(row.get("status") == "community_reference", f"Mars entry {index} must remain a community reference")
    require(row.get("provenance_type") == "community_reference", f"Mars entry {index} is missing community provenance")
    require(bool(row.get("provenance_note")) and "دفترچه رسمی" in row.get("provenance_note", ""), f"Mars entry {index} is missing official-manual limitation")
    require(bool(row.get("external_reference_urls")), f"Mars entry {index} is missing comparison references")
mars_guides = [g for g in read_json("repair_guides.fa.json").get("guides", []) if g.get("brand") == "مارس" and g.get("category") == "کدخطا"]
require(len(mars_guides) == 1 and mars_guides[0].get("status") == "needs_review", "Mars extracted code guide must remain needs_review")

fondital_catalogue = next((b for b in brand_rows if b.get("name") == "فوندیتال"), None)
require(fondital_catalogue is not None and fondital_catalogue.get("models") == ["ANTEA CTFS 40 (دفترچه IST 03 C 996 - 08)"], "Fondital model scope must remain limited to the verified ANTEA CTFS 40 manual")
fondital_rows = [r for r in rows if r.get("brand") == "فوندیتال"]
require(len(fondital_rows) == 11, "Fondital must contain the 11 codes verified in the ANTEA CTFS 40 manual")
require({r.get("code") for r in fondital_rows} == {"E01","E02","E03","E04","E05","E06","E31","E41","E72","E76","E99"}, "Fondital code set differs from the verified manual")
for index, row in enumerate(fondital_rows):
    require(row.get("status") == "verified_from_official_manual", f"Fondital entry {index} must be official-manual sourced")
    require(row.get("provenance_type") == "official_manual", f"Fondital entry {index} is missing official provenance")
    require(row.get("compatible_models") == ["ANTEA CTFS 40 (دفترچه IST 03 C 996 - 08)"], f"Fondital entry {index} exceeds the verified model scope")
    require("fondital.com" in row.get("source_url", ""), f"Fondital entry {index} must cite the manufacturer-hosted manual")
# ZASS brand identity conflict: retain the 17 secondary references, but never present them as confirmed gas-boiler codes until model/board evidence is supplied.
zass_rows = [r for r in rows if r.get("brand") == "زاس"]
require(len(zass_rows) == 17, "ZASS secondary references must be preserved as 17 rows")
for index, row in enumerate(zass_rows):
    require(row.get("status") == "needs_review", f"ZASS entry {index} must remain unresolved pending brand/model identity verification")
    require(row.get("provenance_type") == "community_reference", f"ZASS entry {index} must retain secondary-source provenance")
    require("هویت" in row.get("provenance_note", "") and "پلاک" in row.get("provenance_note", ""), f"ZASS entry {index} is missing identity-conflict disclosure")

brand_names = []
for index, row in enumerate(brand_rows):
    require(isinstance(row, dict) and bool(row.get("name")), f"brand entry {index} needs a name")
    require(isinstance(row.get("models", []), list), f"brand entry {index} models must be an array")
    brand_names.append(row["name"])
require(len(brand_names) == len(set(brand_names)), "brand catalogue contains duplicate names")

# Every logo_key must resolve to a bundled PNG; this catches broken brand cards
# before Flutter compilation instead of silently shipping missing images.
logo_dir = ROOT / "assets" / "brands"
logo_keys = [row.get("logo_key") for row in brand_rows if row.get("logo_key")]
require(len(logo_keys) == len(set(logo_keys)), "brand catalogue contains duplicate logo_key values")
for key in logo_keys:
    logo_path = logo_dir / f"{key}.png"
    require(logo_path.is_file(), f"brand logo asset is missing: {logo_path.relative_to(ROOT)}")
logo_files = list(logo_dir.glob("*.png"))
require(len(logo_files) == len(logo_keys),
        f"logo count mismatch: {len(logo_files)} PNG files for {len(logo_keys)} logo_key values")

repairs = read_json("repair_guides.fa.json")
guides = repairs.get("guides") if isinstance(repairs, dict) else None
require(isinstance(guides, list) and guides, "repair guides must contain a non-empty guides array")
guide_ids = set()
allowed_guide_statuses = {"verified", "source_extracted", "needs_review"}
for index, guide in enumerate(guides):
    require(isinstance(guide, dict), f"repair guide {index} must be an object")
    for key in ("id", "title", "status", "summary", "source"):
        require(bool(guide.get(key)), f"repair guide {index} is missing {key}")
    require(guide["status"] in allowed_guide_statuses, f"repair guide {index} has unknown status {guide['status']}")
    require(isinstance(guide.get("diagnostic_steps", []), list), f"repair guide {index} diagnostic_steps must be an array")
    require(bool(guide.get("diagnostic_steps")) or bool(guide.get("repair_guidance")), f"repair guide {index} needs steps or source content")
    require(isinstance(guide.get("models", []), list), f"repair guide {index} models must be an array")
    require(guide["id"] not in guide_ids, f"duplicate repair guide id: {guide['id']}")
    guide_ids.add(guide["id"])



# Flutter is the sole source of bundled offline data; no native mirror is maintained.

botan_rows = [r for r in rows if r.get("brand") == "بوتان"]
iran_rows = [r for r in rows if r.get("brand") == "ایران رادیاتور"]
lorch_rows = [r for r in rows if r.get("brand") == "لورچ"]
isatis_rows = [r for r in rows if r.get("brand") == "ایساتیس"]
ariston_rows = [r for r in rows if r.get("brand") == "آریستون"]
alzan_rows = [r for r in rows if r.get("brand") == "آلزان"]
amatis_rows = [r for r in rows if r.get("brand") == "آماتیس"]
airfel_rows = [r for r in rows if r.get("brand") == "ایرفل"]
immergas_rows = [r for r in rows if r.get("brand") == "ایمرگاز"]
baxi_rows = [r for r in rows if r.get("brand") == "باکسی"]
baymak_rows = [r for r in rows if r.get("brand") == "بایماک"]
bosch_rows = [r for r in rows if r.get("brand") == "بوش"]
tachi_rows = [r for r in rows if r.get("brand") == "تاچی"]
ferroli_rows = [r for r in rows if r.get("brand") == "فرولی"]
fondital_rows = [r for r in rows if r.get("brand") == "فوندیتال"]
print("OK: {} errors; Botan {} ({} official / {} community); Iran Radiator {} ({} official / {} community); Lorch {} community; Isatis {} community; Ariston {} ({} official / {} community); Alzan {} ({} official / {} community); Amatis {} ({} official / {} community); Airfel {} official; Immergas {} official; Baxi {} ({} official support / {} community); Baymak {} official; Bosch {} total ({} official manual); Tachi {} ({} community Type A/B, {} unresolved Type C/D/ECO); Ferroli {} unresolved; Mars {} community; {} unresolved preserved, {} brands, {} guides; no duplicate keys.".format(len(rows), len(botan_rows), sum(1 for r in botan_rows if r.get("status") == "verified_from_official_manual"), sum(1 for r in botan_rows if r.get("status") == "community_reference"), len(iran_rows), sum(1 for r in iran_rows if r.get("status") == "verified_from_official_manual"), sum(1 for r in iran_rows if r.get("status") == "community_reference"), len(lorch_rows), len(isatis_rows), len(ariston_rows), sum(1 for r in ariston_rows if r.get("status") == "verified_from_official_manual"), sum(1 for r in ariston_rows if r.get("status") == "community_reference"), len(alzan_rows), sum(1 for r in alzan_rows if r.get("status") == "verified_from_official_manual"), sum(1 for r in alzan_rows if r.get("status") == "community_reference"), len(amatis_rows), sum(1 for r in amatis_rows if r.get("status") == "verified_from_official_manual"), sum(1 for r in amatis_rows if r.get("status") == "community_reference"), len(airfel_rows), len(immergas_rows), len(baxi_rows), sum(1 for r in baxi_rows if r.get("provenance_type") == "official_support_page"), sum(1 for r in baxi_rows if r.get("provenance_type") == "community_reference"), len(baymak_rows), len(bosch_rows), sum(1 for r in bosch_rows if r.get("status") == "verified_from_official_manual"), len(tachi_rows), sum(1 for r in tachi_rows if r.get("status") == "community_reference"), sum(1 for r in tachi_rows if r.get("status") == "needs_review"), len(ferroli_rows), len(mars_rows), len(unresolved), len(brand_rows), len(guides)))
print("Fondital {} official-manual entries (ANTEA CTFS 40 only).".format(len(fondital_rows)))
