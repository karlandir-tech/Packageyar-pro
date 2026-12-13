// PackageYar PRO Flutter application
import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle, SystemNavigator;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'ai/ai_assistant_screen.dart';

void main() => runApp(const PackageYarApp());

bool _lightPalette = false;
Color get ink => _lightPalette ? const Color(0xFFF2F5FA) : const Color(0xFF071735);
Color get panel => _lightPalette ? const Color(0xFFFFFFFF) : const Color(0xFF10264A);
Color get panel2 => _lightPalette ? const Color(0xFFF7F9FC) : const Color(0xFF15345F);
Color get champagne => _lightPalette ? const Color(0xFF9A6B18) : const Color(0xFFE8B943);
Color get softText => _lightPalette ? const Color(0xFF647084) : const Color(0xFFB8C6DA);
Color get line => _lightPalette ? const Color(0xFFDCE3ED) : const Color(0xFF29466E);
Color get green => _lightPalette ? const Color(0xFF16845D) : const Color(0xFF65C7A2);
const Color errorAccent = Color(0xFFFF8A80);


/// Offline data access. Source files are packaged as Flutter assets.
class PackageYarData {
  static Future<Map<String, dynamic>>? _errors;
  static Future<Map<String, dynamic>>? _brands;
  static Future<Map<String, dynamic>>? _guides;
  static Future<Map<String, dynamic>>? _sourceOnly;
  static Future<List<Map<String, dynamic>>>? _sourceErrorEntries;

  static Future<Map<String, dynamic>> errors() => sourceOnly();
  static Future<Map<String, dynamic>> brands() => _brands ??= _read('assets/database/brands_models.fa.json').catchError((Object error) {
    _brands = null;
    throw error;
  });
  static Future<Map<String, dynamic>> guides() => _guides ??= _read('assets/database/repair_guides.fa.json').catchError((Object error) {
    _guides = null;
    throw error;
  });
  static Future<Map<String, dynamic>> sourceOnly() => _sourceOnly ??= _read('assets/database/error_codes.sources_only.fa.json').catchError((Object error) {
    _sourceOnly = null;
    throw error;
  });

  @visibleForTesting
  static void resetCacheForTests() {
    _errors = null;
    _brands = null;
    _guides = null;
    _sourceOnly = null;
    _sourceErrorEntries = null;
  }

  static Future<Map<String, dynamic>> _read(String path) async {
    final raw = await rootBundle.loadString(path);
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  static String _canonicalBrandKey(Object? value) {
    var text = normalizeSearchText(value);
    // When a Persian brand name exists, ignore the optional Latin transliteration
    // so the same manufacturer in the two APKs is treated as one brand.
    if (RegExp(r'[\u0600-\u06FF]').hasMatch(text)) {
      text = text.replaceAll(RegExp(r'[a-z0-9]+'), ' ');
    }
    return text.replaceAll(RegExp(r'[^\u0600-\u06FFa-z0-9]+'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static String _cleanSourceText(Object? value) => (value ?? '').toString()
      .replaceAll('\u00a0', ' ')
      .replaceAll('\r\n', '\n')
      .replaceAll('\r', '\n')
      .replaceAll(RegExp(r'[ \t]+'), ' ')
      .replaceAll(RegExp(r'\n{3,}'), '\n\n')
      .trim();

  static Future<List<Map<String, dynamic>>> errorEntries() =>
      _sourceErrorEntries ??= _buildErrorEntries().catchError((Object error) {
        _sourceErrorEntries = null;
        throw error;
      });

  static Future<List<Map<String, dynamic>>> _buildErrorEntries() async {
    final data = await sourceOnly();
    final trouble = data['troubleshooting_apk'] as Map? ?? const {};
    final troubleRows = trouble['records'] as List? ?? const [];
    final board = data['board_package_apk'] as Map? ?? const {};
    final boardRows = board['error_records'] as List? ?? const [];
    final grouped = <String, Map<String, dynamic>>{};

    void addRecord(Map<String, dynamic> row, String sourceName) {
      final brand = (row['brand'] ?? '').toString().trim();
      final model = (row['model'] ?? row['family'] ?? '').toString().trim();
      final code = (row['code'] ?? '').toString().trim();
      final description = _cleanSourceText(row['description'] ?? row['summary']);
      if (brand.isEmpty || code.isEmpty) return;
      final key = '${_canonicalBrandKey(brand)}|${normalizeSearchText(model)}|${normalizeSearchText(code)}';
      final variant = <String, dynamic>{
        'source': 'karland.ir',
        'origin_source': sourceName,
        'description': description,
        'source_page_refs': row['source_page_refs'] ?? (row['source_section_index'] == null ? const [] : ['section_${row['source_section_index']}']),
      };
      final existing = grouped[key];
      if (existing == null) {
        grouped[key] = <String, dynamic>{
          'brand': brand, 'code': code, 'family': model,
          'compatible_models': model.isEmpty ? <String>[] : [model],
          'summary': description.isEmpty ? 'در فایل منبع برای این کد شرح متنی ثبت نشده است.' : description,
          'description': description, 'source': 'karland.ir',
          'source_variants': <Map<String, dynamic>>[variant],
          'status': 'needs_review',
          'technical_status': 'استخراج مستقیم از دو APK؛ تطبیق فنی مستقل انجام نشده است.',
          'editorial_status': 'فقط پاک‌سازی فاصله‌ها و شکست خطوط؛ معنی فنی متن تغییر داده نشده است.',
        };
        return;
      }
      final variants = existing['source_variants'] as List<Map<String, dynamic>>;
      if (!variants.any((v) => v['origin_source'] == sourceName && v['description'] == description)) variants.add(variant);
      existing['source'] = 'karland.ir';
      // Keep the most informative source text as the primary display, while
      // retaining every distinct source wording in source_variants.
      if (description.length > (existing['description'] ?? '').toString().length) {
        existing['description'] = description;
        existing['summary'] = description;
        existing['brand'] = brand;
      }
    }

    for (final value in troubleRows.whereType<Map>()) {
      addRecord(Map<String, dynamic>.from(value), 'عیب‌یابی پکیج');
    }
    for (final value in boardRows.whereType<Map>()) {
      addRecord(Map<String, dynamic>.from(value), 'برد پکیج');
    }
    final result = grouped.values.toList();
    result.sort((a, b) {
      final brandOrder = _canonicalBrandKey(a['brand']).compareTo(_canonicalBrandKey(b['brand']));
      if (brandOrder != 0) return brandOrder;
      final modelOrder = normalizeSearchText(a['family']).compareTo(normalizeSearchText(b['family']));
      if (modelOrder != 0) return modelOrder;
      return normalizeSearchText(a['code']).compareTo(normalizeSearchText(b['code']));
    });
    return result;
  }

  static Future<List<Map<String, dynamic>>> sourceModelsForBrand(String brand) async {
    final catalogue = await brandEntries();
    final brandKey = _canonicalBrandKey(brand);
    Map<String, dynamic>? selected;
    for (final entry in catalogue) {
      if (_canonicalBrandKey(entry['name']) == brandKey) {
        selected = entry;
        break;
      }
    }
    if (selected == null) return <Map<String, dynamic>>[];

    final rows = await errorEntries();
    final matchingRows = rows.where((row) => _canonicalBrandKey(row['brand']) == brandKey).toList();
    final rawModels = (selected['models'] as List? ?? const [])
        .map((value) => value.toString().trim())
        .where((value) => value.isNotEmpty)
        .toSet()
        .toList();
    final result = <Map<String, dynamic>>[];
    for (final model in rawModels) {
      final modelKey = normalizeSearchText(model);
      final count = matchingRows.where((row) =>
          normalizeSearchText(row['family'] ?? row['model']) == modelKey).length;
      result.add(<String, dynamic>{
        'name': model,
        'filter_key': model,
        'record_count': count,
      });
    }
    final unassignedCount = matchingRows.where((row) =>
        normalizeSearchText(row['family'] ?? row['model']).isEmpty).length;
    if (unassignedCount > 0) {
      result.add(<String, dynamic>{
        'name': 'کدهای عمومی برند • مدل نامشخص',
        'filter_key': '__unassigned__',
        'record_count': unassignedCount,
      });
    }
    return result;
  }

  static Future<List<Map<String, dynamic>>> sourceErrorsForModel(String brand, String model) async {
    final rows = await errorEntries();
    final b = _canonicalBrandKey(brand), m = normalizeSearchText(model);
    return rows.where((e) {
      final eb = _canonicalBrandKey(e['brand']);
      final modelMatches = model == '__unassigned__' ? normalizeSearchText(e['family']).isEmpty : normalizeSearchText(e['family']) == m;
      return eb == b && modelMatches;
    }).toList();
  }

  static Future<List<Map<String, dynamic>>> boardRepairArticles(String brand) async {
    final data = await sourceOnly();
    final board = data['board_package_apk'] as Map? ?? const {};
    final rows = board['repair_articles'] as List? ?? const [];
    final needle = normalizeSearchText(brand);
    return rows.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).where((row) {
      final title = normalizeSearchText(row['title']);
      final category = normalizeSearchText(row['category']);
      if (category.contains('عیوب شایع')) return title == needle || title.contains(needle) || needle.contains(title);
      const useful = ['عیب یابی دستگاه', 'توصیه های ایمنی', 'شیرگاز', 'فلومتر', 'پمپ سیرکولاسیون', 'فن الکتریکی', 'ان تی سی', 'محرک شیر سراهی', 'ریگلاژ پکیج', 'شستشوی مدار'];
      return useful.contains(title);
    }).toList();
  }

  static Future<Map<String, dynamic>?> boardSectionForBrand(String brand) async {
    final data = await sourceOnly();
    final board = data['board_package_apk'] as Map? ?? const {};
    final rows = board['sections'] as List? ?? const [];
    final needle = normalizeSearchText(brand);
    for (final value in rows.whereType<Map>()) {
      final row = Map<String, dynamic>.from(value);
      final candidate = normalizeSearchText(row['brand']);
      if (candidate == needle || candidate.contains(needle) || needle.contains(candidate)) {
        final errorRows = (board['error_records'] as List? ?? const []).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).where((e) => normalizeSearchText(e['brand']) == candidate).map((e) => <String, dynamic>{
          'brand': e['brand'], 'code': e['code'], 'family': e['model'],
          'compatible_models': (e['model'] ?? '').toString().isEmpty ? <String>[] : [e['model']],
          'summary': e['description'], 'description': e['description'], 'source': 'karland.ir',
          'status': 'needs_review', 'technical_status': 'استخراج از APK برد پکیج؛ تأیید فنی مستقل نشده است.',
        }).toList();
        row['error_records'] = errorRows;
        return row;
      }
    }
    return null;
  }

  static Future<List<Map<String, dynamic>>> unresolvedErrorEntries() async {
    final data = await errors();
    final rows = data['unresolved_entries'] as List? ?? const [];
    return rows.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
  }

  static Future<List<Map<String, dynamic>>> brandEntries() async {
    final data = await brands();
    final rows = data['brands'] as List? ?? const [];
    return rows.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
  }

  static Future<List<Map<String, dynamic>>> guideEntries() async {
    // Use the structured, curated offline guide database. The older v100
    // implementation accidentally displayed only the 55 raw board-APK
    // articles and left the packaged 257 structured guides unused.
    final data = await guides();
    final rows = data['guides'] as List? ?? const [];
    return rows.whereType<Map>().map((value) {
      final row = Map<String, dynamic>.from(value);
      final description = (row['repair_guidance'] ?? row['summary'] ?? '').toString();
      return <String, dynamic>{
        ...row,
        'id': (row['id'] ?? '').toString(),
        'brand': (row['brand'] ?? 'عمومی').toString(),
        'title': (row['title'] ?? 'راهنمای تعمیر').toString(),
        'category': (row['category'] ?? 'عمومی').toString(),
        'summary': (row['summary'] ?? description).toString(),
        'symptoms': row['symptoms'] is List ? row['symptoms'] : <String>[],
        'models': row['models'] is List ? row['models'] : <String>[],
        'diagnostic_steps': row['diagnostic_steps'] is List ? row['diagnostic_steps'] : <String>[],
        'repair_guidance': description,
        'safety': (row['safety'] ?? '').toString(),
        'source': 'karland.ir',
        'status': (row['status'] ?? 'needs_review').toString(),
      };
    }).toList();
  }

  static bool matchesGuide(Map<String, dynamic> item, String query) {
    final needle = normalizeSearchText(query);
    if (needle.isEmpty) return false;
    const fields = ['brand', 'title', 'category', 'summary', 'symptoms', 'models', 'diagnostic_steps', 'repair_guidance', 'safety', 'source'];
    for (final key in fields) {
      final value = item[key];
      final values = value is Iterable ? value : [value];
      for (final part in values) {
        if (normalizeSearchText(part).contains(needle)) return true;
      }
    }
    return false;
  }

  /// Normalize Persian/Arabic text and digits before local offline search.
  static String normalizeSearchText(Object? value) {
    var text = (value ?? '').toString().toLowerCase();
    const persianDigits = '۰۱۲۳۴۵۶۷۸۹';
    const arabicDigits = '٠١٢٣٤٥٦٧٨٩';
    const latinDigits = '0123456789';
    for (var i = 0; i < 10; i++) {
      text = text.replaceAll(persianDigits[i], latinDigits[i]);
      text = text.replaceAll(arabicDigits[i], latinDigits[i]);
    }
    return text
        .replaceAll('ي', 'ی')
        .replaceAll('ى', 'ی')
        .replaceAll('ك', 'ک')
        .replaceAll('ة', 'ه')
        .replaceAll('ۀ', 'ه')
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ی')
        .replaceAll(RegExp(r'[\u200c\u200e\u200f\u202a-\u202e]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  /// Search across all user-facing diagnostic fields, not only the title.
  static bool matchesError(Map<String, dynamic> item, String query) {
    final needle = normalizeSearchText(query);
    if (needle.isEmpty) return false;
    final searchable = <String>[
      'brand', 'family', 'code', 'summary', 'description', 'solution', 'safety', 'source',
      'source_url', 'source_title', 'source_page', 'status', 'technical_status', 'editorial_status', 'provenance_note', 'provenance_type', 'compatible_models', 'models',
      'possible_causes', 'safe_checks', 'led_green', 'led_red', 'lock_state',
    ];
    for (final key in searchable) {
      final value = item[key];
      final values = value is Iterable ? value : [value];
      for (final part in values) {
        if (normalizeSearchText(part).contains(needle)) return true;
      }
    }
    return false;
  }
}

Future<String> _loadAiKnowledgeContext(String question) async {
  final query = PackageYarData.normalizeSearchText(question);
  if (query.isEmpty) return '';
  const stopWords = {
    'برای', 'از', 'به', 'با', 'در', 'را', 'و', 'که', 'این', 'آن', 'من',
    'چی', 'چطور', 'چگونه', 'مشکل', 'دارم', 'میشه', 'لطفا', 'پکیج',
    'دستگاه', 'می', 'کند', 'کرده', 'است', 'هست', 'یک', 'رو', 'چه',
    'چرا', 'نمی', 'کار', 'کارکرد', 'سلام', 'مدل', 'مشکلش', 'بهش', 'میگم', 'بگم', 'مثلا', 'یه', 'بعد', 'حالا'
  };
  String canonical(Object? value) => PackageYarData.normalizeSearchText(value)
      .replaceAll(RegExp(r'[^\u0600-\u06FFa-z0-9]+'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ').trim();
  final queryKey = canonical(question);
  final allTerms = queryKey.split(' ').where((word) => word.length > 1 && !stopWords.contains(word)).toSet();

  String? selectedBrand;
  String? selectedModel;
  try {
    final brands = await PackageYarData.brandEntries();
    for (final brand in brands) {
      final brandName = (brand['name'] ?? '').toString();
      final models = (brand['models'] as List? ?? const []).map((e) => e.toString()).toList();
      for (final model in models) {
        final key = canonical(model);
        final modelMentioned = key.length >= 3 && (' ' + queryKey + ' ').contains(' ' + key + ' ');
        final optimaAlias = key == 'optima' && queryKey.contains('اپتیما');
        if (modelMentioned || optimaAlias) {
          if (selectedModel == null || key.length > canonical(selectedModel).length) {
            selectedModel = model;
            selectedBrand = brandName;
          }
        }
      }
    }
    if (selectedBrand == null) {
      for (final brand in brands) {
        final name = canonical(brand['name']);
        if (name.isNotEmpty && (' ' + queryKey + ' ').contains(' ' + name + ' ')) {
          selectedBrand = brand['name'].toString();
          break;
        }
      }
    }
  } catch (_) {}

  final prefixedCode = RegExp(r'\b[efa]\s*\d{1,3}\b', caseSensitive: false).firstMatch(query);
  final numericCode = RegExp(r'(?:کد|خطا|ارور)\s*(\d{1,3})').firstMatch(query);
  final errorCode = (prefixedCode?.group(0) ?? numericCode?.group(1))?.replaceAll(' ', '').toUpperCase();
  if (selectedBrand == null && selectedModel == null && (errorCode != null || allTerms.isNotEmpty)) {
    return 'برای اینکه پاسخ اشتباه از برند یا مدل دیگری نمایش داده نشود، لطفاً نام برند و مدل دقیق پکیج را هم بنویس. کد خطا یا علائم خرابی را نیز ذکر کن.';
  }
  final modelTerms = canonical(selectedModel).split(' ').where((e) => e.isNotEmpty).toSet();
  if (canonical(selectedModel) == 'optima') modelTerms.add('اپتیما');
  final brandTerms = canonical(selectedBrand).split(' ').where((e) => e.isNotEmpty).toSet();
  final symptomTerms = allTerms.where((term) => !modelTerms.contains(term) && !brandTerms.contains(term))
      .where((term) => !RegExp(r'^\d+$').hasMatch(term) && !RegExp(r'^[a-z]?\d+$').hasMatch(term)).toSet();

  final out = StringBuffer();
  if (selectedBrand != null || selectedModel != null || errorCode != null) {
    out.writeln('زمینه تشخیص:');
    if (selectedBrand != null) out.writeln('برند: ' + selectedBrand);
    if (selectedModel != null) out.writeln('مدل: ' + selectedModel);
    if (errorCode != null) out.writeln('کد اعلام‌شده: ' + errorCode);
    out.writeln();
  }
  if (selectedModel != null && errorCode == null && symptomTerms.isEmpty) {
    return out.toString() + 'برای مدل ' + selectedModel + ' شناسایی انجام شد؛ اما هنوز علامت خرابی یا کد خطا مشخص نیست. لطفاً کد نمایشگر، وضعیت چراغ‌ها یا شرح دقیق علائم را بنویس.';
  }
  if (selectedBrand != null && selectedModel == null && errorCode == null && symptomTerms.isEmpty) {
    return out.toString() + 'برند دستگاه مشخص شد، اما مدل و نشانه خرابی مشخص نیست. لطفاً مدل روی پلاک یا کد خطا را بنویس.';
  }

  int overlapScore(Map<String, dynamic> row, List<String> fields) {
    final haystack = fields.map((field) {
      final value = row[field];
      if (value is Iterable) return value.map(canonical).join(' ');
      return canonical(value);
    }).join(' ');
    return symptomTerms.where((term) => haystack.contains(term)).length;
  }
  bool sameBrand(Map<String, dynamic> row) =>
      selectedBrand == null || canonical(row['brand']) == canonical(selectedBrand);
  bool sameModel(Map<String, dynamic> row) {
    if (selectedModel == null) return true;
    final rowModel = canonical(row['family'] ?? row['model']);
    final requested = canonical(selectedModel);
    return rowModel.isNotEmpty && (rowModel == requested || rowModel.contains(requested) || requested.contains(rowModel));
  }

  final matchedErrors = <({Map<String, dynamic> row, int score})>[];
  try {
    final errors = await PackageYarData.errorEntries();
    for (final row in errors) {
      if (!sameBrand(row) || !sameModel(row)) continue;
      final rowCode = canonical(row['code']).replaceAll(' ', '').toUpperCase();
      if (errorCode != null) {
        if (rowCode == errorCode) matchedErrors.add((row: row, score: 100));
        continue;
      }
      if (symptomTerms.isEmpty) continue;
      final score = overlapScore(row, ['summary', 'description', 'solution', 'possible_causes', 'safe_checks']);
      if (score > 0) matchedErrors.add((row: row, score: score));
    }
    matchedErrors.sort((a, b) => b.score.compareTo(a.score));
  } catch (_) {}

  var usedRecords = 0;
  for (final match in matchedErrors.take(2)) {
    final row = match.row;
    out.writeln('### رکورد خطای مرتبط');
    out.writeln('**' + row['brand'].toString() + ' — ' + (row['family'] ?? 'مدل نامشخص').toString() + ' — ' + row['code'].toString() + '**');
    final description = (row['summary'] ?? row['description'] ?? '').toString().trim();
    if (description.isNotEmpty) out.writeln(description);
    final solution = (row['solution'] ?? '').toString().trim();
    if (solution.isNotEmpty) out.writeln('اقدام ثبت‌شده: ' + solution);
    out.writeln('وضعیت منبع: ' + (row['status'] ?? 'نیازمند بررسی فنی').toString());
    out.writeln();
    usedRecords++;
  }

  final matchedGuides = <({Map<String, dynamic> row, int score})>[];
  try {
    final guides = await PackageYarData.guideEntries();
    for (final row in guides) {
      if (selectedBrand != null && canonical(row['brand']) != canonical(selectedBrand)) continue;
      final models = (row['models'] as List? ?? const []).map(canonical).toList();
      if (selectedModel != null &&
          !models.any((m) => m == canonical(selectedModel) || m.contains(canonical(selectedModel)) || canonical(selectedModel).contains(m))) continue;
      if (errorCode != null && !canonical(row).contains(canonical(errorCode))) continue;
      final score = overlapScore(row, ['title', 'category', 'summary', 'symptoms', 'models', 'diagnostic_steps', 'repair_guidance']);
      if (score > 0 || (errorCode != null && canonical(row).contains(canonical(errorCode)))) {
        matchedGuides.add((row: row, score: score + (selectedModel != null ? 2 : 0)));
      }
    }
    matchedGuides.sort((a, b) => b.score.compareTo(a.score));
  } catch (_) {}

  for (final match in matchedGuides.take(2)) {
    final row = match.row;
    out.writeln('### راهنمای تعمیر مرتبط');
    out.writeln('**' + row['title'].toString() + '**');
    final summary = (row['summary'] ?? '').toString().trim();
    if (summary.isNotEmpty) out.writeln(summary);
    final steps = (row['diagnostic_steps'] as List? ?? const []).map((e) => e.toString()).where((e) => e.trim().isNotEmpty).take(4).toList();
    if (steps.isNotEmpty) {
      out.writeln('مراحل بررسی:');
      for (var i = 0; i < steps.length; i++) {
        out.writeln((i + 1).toString() + '. ' + steps[i]);
      }
    }
    final repair = (row['repair_guidance'] ?? '').toString().trim();
    if (repair.isNotEmpty) out.writeln('راهنمای تعمیر: ' + repair);
    final safety = (row['safety'] ?? '').toString().trim();
    if (safety.isNotEmpty) out.writeln('ایمنی: ' + safety);
    out.writeln('وضعیت منبع: ' + (row['status'] ?? 'نیازمند بررسی').toString());
    out.writeln();
    usedRecords++;
  }

  if (usedRecords == 0) {
    if (selectedModel != null) {
      return out.toString() + 'در بانک فعلی، مطلبی که هم‌زمان با مدل ' + selectedModel + ' و علائم گفته‌شده تطبیق داشته باشد پیدا نشد. برای جلوگیری از نمایش راهنمای مدل دیگر، نتیجه نامرتبط نشان داده نمی‌شود. لطفاً کد خطا یا نشانه دقیق‌تری بفرست.';
    }
    if (selectedBrand != null) {
      return out.toString() + 'برای این شرح، رکوردی با تطبیق کافی در بانک ' + selectedBrand + ' پیدا نشد. مدل دقیق و کد/علامت خرابی را مشخص کن.';
    }
    return '';
  }
  out.writeln('نکته: رکوردهای دارای وضعیت «نیازمند بررسی» تأییدیه رسمی سازنده نیستند.');
  return out.toString().trim();
}

class PackageYarApp extends StatefulWidget {
  const PackageYarApp({super.key});
  @override
  State<PackageYarApp> createState() => _PackageYarAppState();
}

class _PackageYarAppState extends State<PackageYarApp> with WidgetsBindingObserver {
  ThemeMode _themeMode = ThemeMode.dark;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('app_theme_mode') ?? 'dark';
    if (!mounted) return;
    setState(() => _themeMode = _modeFromString(saved));
    _syncPalette();
  }

  ThemeMode _modeFromString(String value) {
    switch (value) {
      case 'light': return ThemeMode.light;
      case 'system': return ThemeMode.system;
      default: return ThemeMode.dark;
    }
  }

  String _modeToString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light: return 'light';
      case ThemeMode.system: return 'system';
      case ThemeMode.dark: return 'dark';
    }
  }

  Future<void> _setThemeMode(ThemeMode mode) async {
    setState(() => _themeMode = mode);
    _syncPalette();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_theme_mode', _modeToString(mode));
  }

  void _syncPalette() {
    final brightness = _themeMode == ThemeMode.system
        ? WidgetsBinding.instance.platformDispatcher.platformBrightness
        : (_themeMode == ThemeMode.light ? Brightness.light : Brightness.dark);
    _lightPalette = brightness == Brightness.light;
  }

  @override
  void didChangePlatformBrightness() {
    if (_themeMode == ThemeMode.system) {
      setState(_syncPalette);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  ThemeData _buildTheme(Brightness brightness) {
    final light = brightness == Brightness.light;
    final scheme = ColorScheme.fromSeed(
      seedColor: light ? const Color(0xFF9A6B18) : const Color(0xFFE8B943),
      brightness: brightness,
      surface: light ? const Color(0xFFFFFFFF) : const Color(0xFF10264A),
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: light ? const Color(0xFFF2F5FA) : const Color(0xFF071735),
      colorScheme: scheme.copyWith(
        primary: light ? const Color(0xFF9A6B18) : const Color(0xFFE8B943),
        secondary: light ? const Color(0xFF9A6B18) : const Color(0xFFE8B943),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: light ? const Color(0xFFF2F5FA) : const Color(0xFF071735),
        foregroundColor: light ? const Color(0xFF17253E) : Colors.white,
        centerTitle: false,
        elevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: light ? const Color(0xFFFFFFFF) : const Color(0xFF10264A),
        indicatorColor: (light ? const Color(0xFF9A6B18) : const Color(0xFFE8B943)).withValues(alpha: .16),
        labelTextStyle: WidgetStatePropertyAll(TextStyle(
          color: light ? const Color(0xFF334155) : const Color(0xFFAAB5CA),
          fontSize: 11,
        )),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: light ? const Color(0xFFFFFFFF) : const Color(0xFF10264A),
        hintStyle: TextStyle(color: light ? const Color(0xFF647084) : const Color(0xFFAAB5CA), fontSize: 13),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: light ? const Color(0xFFDCE3ED) : const Color(0xFF29466E)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: light ? const Color(0xFFDCE3ED) : const Color(0xFF29466E)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: light ? const Color(0xFF9A6B18) : const Color(0xFFE8B943), width: 1.3),
        ),
      ),
      cardColor: light ? const Color(0xFFFFFFFF) : const Color(0xFF10264A),
      dividerColor: light ? const Color(0xFFDCE3ED) : const Color(0xFF29466E),
    );
  }

  @override
  Widget build(BuildContext context) {
    _syncPalette();
    return MaterialApp(
      title: 'پکیج‌یار PRO',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      themeMode: _themeMode,
      home: MainShell(
        themeMode: _themeMode,
        onThemeChanged: _setThemeMode,
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeChanged;
  const MainShell({super.key, required this.themeMode, required this.onThemeChanged});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;
  final List<bool> _visitedTabs = [true, false, false, false];
  DateTime _lastBackPress = DateTime.fromMillisecondsSinceEpoch(0);

  List<Widget> get pages => [
    HomeScreen(onOpen: openFeature, onSearch: _openHomeSearch),
    const ErrorSearchScreen(),
    const HistoryScreen(),
    ProfileScreen(themeMode: widget.themeMode, onThemeChanged: widget.onThemeChanged),
  ];

  void _selectTab(int value) {
    if (value < 0 || value >= _visitedTabs.length) return;
    setState(() {
      index = value;
      _visitedTabs[value] = true;
    });
  }

  void _openHomeSearch(String query) {
    Navigator.of(context).push(_softPageRoute(
      builder: (_) => ErrorSearchScreen(initialQuery: query),
    ));
  }

  void openFeature(Feature feature) {
    Navigator.of(context).push(_softPageRoute(
      builder: (_) => (feature.tag == 'عیب‌یابی' || feature.tag == 'بانک دستگاه‌ها')
          ? _ModuleSectionScreen(
              feature: feature,
              entry: const _ModuleEntry(
                'بانک برندها',
                'ابتدا برند دستگاه را انتخاب کنید؛ سپس مستقیم وارد مدل‌ها و کدهای خطا شوید.',
                Icons.grid_view_rounded,
              ),
            )
          : feature.tag == 'دستیار صوتی'
              ? const VoiceAssistantScreen()
              : feature.tag == 'هوش مصنوعی'
                  ? AiAssistantScreen(knowledgeLoader: _loadAiKnowledgeContext)
                  : FeatureScreen(feature: feature),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final tabPages = pages;
    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        final now = DateTime.now();
        if (now.difference(_lastBackPress) < const Duration(seconds: 2)) {
          SystemNavigator.pop();
          return;
        }
        _lastBackPress = now;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(const SnackBar(
            content: Text('برای خروج، یک بار دیگر دکمه برگشت را بزنید.'),
            duration: Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ));
      },
      child: Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        // Build tabs on first visit instead of eagerly loading every database
        // while the home screen is opening. Visited tabs remain mounted so
        // their local search/history state is preserved.
        body: Stack(
          fit: StackFit.expand,
          children: [
            for (var i = 0; i < tabPages.length; i++)
              if (_visitedTabs[i])
                Positioned.fill(
                  child: IgnorePointer(
                    ignoring: index != i,
                    child: AnimatedOpacity(
                      opacity: index == i ? 1 : 0,
                      duration: const Duration(milliseconds: 260),
                      curve: Curves.easeOutCubic,
                      child: AnimatedSlide(
                        offset: index == i ? Offset.zero : const Offset(0, .018),
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOutCubic,
                        child: TickerMode(enabled: index == i, child: tabPages[i]),
                      ),
                    ),
                  ),
                ),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          height: 70,
          backgroundColor: panel,
          indicatorColor: champagne.withValues(alpha: .16),
          selectedIndex: index,
          onDestinationSelected: _selectTab,
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'خانه'),
            NavigationDestination(icon: Icon(Icons.search_rounded), selectedIcon: Icon(Icons.manage_search_rounded), label: 'جستجوی خطا'),
            NavigationDestination(icon: Icon(Icons.history_rounded), selectedIcon: Icon(Icons.history), label: 'سوابق'),
            NavigationDestination(icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded), label: 'پروفایل'),
          ],
        ),
      ),
      ),
    );
  }
}

class Feature {
  final String title;
  final String subtitle;
  final IconData icon;
  final String tag;
  const Feature(this.title, this.subtitle, this.icon, this.tag);
}

const List<Feature> features = [
  Feature('انتخاب برند و مدل', 'دسترسی به اطلاعات اختصاصی هر دستگاه', Icons.grid_view_rounded, 'بانک دستگاه‌ها'),
  Feature('راهنمای قطعات', 'شناخت، تست و بررسی قطعات پکیج', Icons.handyman_outlined, 'قطعات'),
  Feature('نقشه و شماتیک برد', 'مسیرها و بخش‌های مدار الکترونیکی', Icons.memory_rounded, 'تعمیر برد'),
  Feature('آموزش تصویری', 'آموزش‌های مرحله‌به‌مرحله تعمیراتی', Icons.play_circle_outline_rounded, 'آموزش'),
  Feature('ابزارهای محاسباتی', 'محاسبات کاربردی و ابزار اندازه‌گیری', Icons.calculate_outlined, 'ابزار'),
  Feature('علاقه‌مندی‌ها', 'دسترسی سریع به موارد ذخیره‌شده', Icons.bookmark_border_rounded, 'ذخیره‌ها'),
  Feature('ثبت گزارش تعمیر', 'ثبت جزئیات و نتیجه هر سرویس', Icons.note_add_outlined, 'گزارش کار'),
  Feature('تست و اندازه‌گیری', 'راهنمای ابزار و روش‌های سنجش', Icons.tune_rounded, 'اندازه‌گیری'),
  Feature('دستیار صوتی', 'جستجو و راهنمای صوتی فارسی و انگلیسی', Icons.record_voice_over_rounded, 'دستیار صوتی'),
  Feature('دستیار هوشمند پکیج‌یار', 'گفت‌وگوی تخصصی با تکیه بر بانک فنی کارلند', Icons.auto_awesome_rounded, 'هوش مصنوعی'),
  Feature('منابع فنی', 'مراجع و مستندات قابل استناد', Icons.library_books_outlined, 'مستندات'),
  Feature('پنل مدیریت', 'مدیریت و انتشار محتوای بانک', Icons.admin_panel_settings_outlined, 'مدیریت محتوا'),
];


Route<T> _softPageRoute<T>({required WidgetBuilder builder}) {
  return PageRouteBuilder<T>(
    pageBuilder: (context, animation, secondaryAnimation) => builder(context),
    transitionDuration: const Duration(milliseconds: 420),
    reverseTransitionDuration: const Duration(milliseconds: 300),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
      final slide = Tween<Offset>(begin: const Offset(0, .035), end: Offset.zero).animate(curved);
      final scale = Tween<double>(begin: .985, end: 1).animate(curved);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: slide,
          child: ScaleTransition(scale: scale, child: child),
        ),
      );
    },
  );
}

class HomeScreen extends StatelessWidget {
  final ValueChanged<Feature> onOpen;
  final ValueChanged<String> onSearch;
  const HomeScreen({super.key, required this.onOpen, required this.onSearch});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _HomeHeader()),
          SliverToBoxAdapter(child: _BrandOrbitCard(onSelect: (brand) => Navigator.of(context).push(
            _softPageRoute(builder: (_) => _BrandModelsScreen(brand: brand)),
          ))),
          SliverToBoxAdapter(child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 17, 18, 0),
            child: _SmartHomeSearch(onSearch: onSearch),
          )),
          SliverToBoxAdapter(child: _SectionHeading(title: 'دسترسی سریع', action: 'همه بخش‌ها')),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, i) => _FeatureCard(feature: features[i], onTap: () => onOpen(features[i])),
                childCount: features.length,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 11,
                crossAxisSpacing: 11,
                childAspectRatio: 1.36,
              ),
            ),
          ),
          SliverToBoxAdapter(child: _SectionHeading(title: 'وضعیت بانک اطلاعات', action: 'آفلاین')),
          SliverToBoxAdapter(child: _DatabaseStatusCard()),
          const SliverToBoxAdapter(child: SizedBox(height: 22)),
        ],
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 17, 20, 18),
    child: Row(children: [
      Container(
        width: 46, height: 46,
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [champagne, Color(0xFF9B7940)]),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Icon(Icons.local_fire_department_rounded, color: ink, size: 29),
      ),
      const SizedBox(width: 11),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('پکیج‌یار', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, letterSpacing: -.5)),
        Text('دستیار تخصصی تعمیرکاران', style: TextStyle(color: softText, fontSize: 11)),
      ])),
      IconButton(
        onPressed: () => _message(context, 'اعلان‌ها', 'در حال حاضر اعلان جدیدی وجود ندارد.'),
        icon: Icon(Icons.notifications_none_rounded, color: champagne),
        style: IconButton.styleFrom(backgroundColor: panel, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
      ),
    ]),
  );
}

class _BrandOrbitCard extends StatefulWidget {
  final ValueChanged<String> onSelect;
  const _BrandOrbitCard({required this.onSelect});
  @override
  State<_BrandOrbitCard> createState() => _BrandOrbitCardState();
}

class _BrandOrbitCardState extends State<_BrandOrbitCard> {
  List<({String name, String? logo})> _brands = [
    (name: 'بوتان', logo: null),
    (name: 'ایران رادیاتور', logo: 'iran_radiator'),
    (name: 'لورچ', logo: 'lorch'),
    (name: 'ایساتیس', logo: 'eysatis'),
  ];
  late final Timer _brandTimer;
  int _index = 0;
  bool _isPaused = false;
  double _dragOffset = 0;
  @override
  void initState() {
    super.initState();
    _loadAllBrands();
    _brandTimer = Timer.periodic(const Duration(milliseconds: 3200), (_) {
      if (!mounted || _isPaused || _brands.length < 2) return;
      setState(() => _index = (_index + 1) % _brands.length);
    });
  }

  Future<void> _loadAllBrands() async {
    try {
      final data = await PackageYarData.brands();
      final rows = (data['brands'] as List? ?? const [])
          .whereType<Map>()
          .map((row) => (
            name: (row['name'] ?? '').toString().trim(),
            logo: (row['logo_key'] ?? '').toString().trim().isEmpty ? null : row['logo_key'].toString().trim(),
          ))
          .where((brand) => brand.name.isNotEmpty)
          .toList();
      if (!mounted || rows.isEmpty) return;
      setState(() {
        _brands = rows;
        _index = 0;
      });
    } catch (_) {
      // Keep the four core brands visible if the local brand index cannot load.
    }
  }
  @override
  void dispose() { _brandTimer.cancel(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final brand = _brands[_index];
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPaused = true),
      onTapCancel: () => setState(() => _isPaused = false),
      onTapUp: (_) => setState(() => _isPaused = false),
      onTap: () => widget.onSelect(brand.name),
      onHorizontalDragStart: (_) => setState(() { _isPaused = true; _dragOffset = 0; }),
      onHorizontalDragUpdate: (details) => setState(() {
        _dragOffset = (_dragOffset + details.delta.dx / MediaQuery.sizeOf(context).width).clamp(-0.42, 0.42);
      }),
      onHorizontalDragEnd: (details) {
        final moved = _dragOffset;
        setState(() {
          final velocity = details.primaryVelocity ?? 0;
          if (moved.abs() > .10 || velocity.abs() > 250) {
            final direction = moved.abs() > .10 ? moved.sign : -velocity.sign;
            _index = (_index + (direction < 0 ? 1 : -1) + _brands.length) % _brands.length;
          }
          _dragOffset = 0;
          _isPaused = false;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        transformAlignment: Alignment.center,
        transform: Matrix4.identity()..setEntry(3, 2, .0018)..rotateY(_dragOffset * .72),
        height: 188,
        margin: const EdgeInsets.symmetric(horizontal: 18),
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          gradient: const LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft,
            colors: [Color(0xFF173B70), Color(0xFF10264A), Color(0xFF071735)]),
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: const Color(0xFFE8B943).withValues(alpha: .58)),
          boxShadow: [
            BoxShadow(color: const Color(0xFF3769B4).withValues(alpha: .24), blurRadius: 28, spreadRadius: 1, offset: const Offset(0, 9)),
            BoxShadow(color: const Color(0xFFE8B943).withValues(alpha: .08), blurRadius: 18, spreadRadius: -4),
          ],
        ),
        child: Stack(children: [
          Positioned(left: -22, top: -34, child: Container(width: 145, height: 145, decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFF8B6DFF).withValues(alpha: .12)))),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Icon(Icons.auto_awesome_rounded, color: Color(0xFFB9C8FF), size: 17),
              const SizedBox(width: 7),
              const Text('دنیای برندهای پکیج', style: TextStyle(color: Color(0xFFEAF0FF), fontSize: 12, fontWeight: FontWeight.w800)),
              const Spacer(),
              Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5), decoration: BoxDecoration(color: Colors.white.withValues(alpha: .10), borderRadius: BorderRadius.circular(20)), child: const Text('انتخاب برند', style: TextStyle(color: Color(0xFFD4DEFF), fontSize: 9))),
            ]),
            const Spacer(),
            Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                AnimatedSwitcher(
                duration: const Duration(milliseconds: 900),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  final rotation = Tween<double>(begin: 1.15, end: 0).animate(
                    CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
                  );
                  return AnimatedBuilder(
                    animation: rotation,
                    child: FadeTransition(opacity: animation, child: child),
                    builder: (context, animatedChild) => Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()..setEntry(3, 2, .0014)..rotateY(rotation.value),
                      child: animatedChild,
                    ),
                  );
                },
                  child: Text(brand.name, key: ValueKey(brand.name), style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900))),
                const SizedBox(height: 6),
                const Text('برندها را تماشا کنید و برای ورود لمس کنید', style: TextStyle(color: Color(0xFFB9C7E8), fontSize: 10)),
                const SizedBox(height: 12),
                Row(children: List.generate(5, (i) => AnimatedContainer(duration: const Duration(milliseconds: 250), margin: const EdgeInsets.only(left: 4), width: i == _index % 5 ? 19 : 5, height: 5, decoration: BoxDecoration(color: i == _index % 5 ? const Color(0xFF9EB5FF) : Colors.white.withValues(alpha: .28), borderRadius: BorderRadius.circular(8))))),
              ])),
              const SizedBox(width: 10),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 950),
                switchInCurve: Curves.easeOutBack,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  final angle = Tween<double>(begin: 1.35, end: 0).animate(
                    CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
                  );
                  return AnimatedBuilder(
                    animation: angle,
                    child: FadeTransition(opacity: animation, child: child),
                    builder: (context, animatedChild) => Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()..setEntry(3, 2, .0018)..rotateY(angle.value),
                      child: animatedChild,
                    ),
                  );
                },
                child: Container(
                key: ValueKey('brand-logo-${brand.name}'),
                width: 108, height: 108,
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .96),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFE8B943), width: 1.6),
                  boxShadow: [BoxShadow(color: const Color(0xFFE8B943).withValues(alpha: .18), blurRadius: 22, spreadRadius: 2)],
                ),
                child: brand.logo == null
                  ? Center(child: Text(brand.name, textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF25345A), fontSize: 17, fontWeight: FontWeight.w900)))
                  : Image.asset('assets/brands/${brand.logo}.png', fit: BoxFit.contain, errorBuilder: (_, __, ___) => Center(child: Text(brand.name, textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF25345A), fontWeight: FontWeight.w900)))),
              ),
              ),
            ]),
          ]),
        ]),
      ),
    );
  }
}

class _SmartHomeSearch extends StatefulWidget {
  final ValueChanged<String> onSearch;
  const _SmartHomeSearch({required this.onSearch});
  @override
  State<_SmartHomeSearch> createState() => _SmartHomeSearchState();
}

class _SmartHomeSearchState extends State<_SmartHomeSearch> {
  final _controller = TextEditingController();
  final _speech = stt.SpeechToText();
  bool _listening = false;
  static const _suggestions = ['بوتان Perla Pro', 'ایران رادیاتور L24FF', 'لورچ آدنا', 'ایساتیس Newstar', 'کد خطای E01', 'کد خطای F24'];

  Future<void> _listen() async {
    try {
      if (_listening) { await _speech.stop(); if (mounted) setState(() => _listening = false); return; }
      final ready = await _speech.initialize(
        onStatus: (status) { if (mounted) setState(() => _listening = status == 'listening'); },
        onError: (error) { if (mounted) { setState(() => _listening = false); _message(context, 'جستجوی صوتی', 'تشخیص گفتار در دسترس نیست: ${error.errorMsg}'); } },
      );
      if (!ready) { if (mounted) _message(context, 'جستجوی صوتی', 'مجوز میکروفون یا سرویس گفتار فارسی گوشی در دسترس نیست.'); return; }
      await _speech.listen(localeId: 'fa-IR', listenFor: const Duration(seconds: 25), pauseFor: const Duration(seconds: 4), onResult: (result) {
        if (!mounted) return;
        setState(() { _controller.text = result.recognizedWords; _controller.selection = TextSelection.collapsed(offset: _controller.text.length); });
      });
    } catch (error) { if (mounted) { setState(() => _listening = false); _message(context, 'جستجوی صوتی', 'خطا در میکروفون: $error'); } }
  }
  @override
  void dispose() { _controller.dispose(); _speech.stop(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final q = _controller.text.trim().toLowerCase();
    final matches = q.isEmpty ? const <String>[] : _suggestions.where((x) => x.toLowerCase().contains(q) || q.split(' ').any((part) => part.length > 1 && x.toLowerCase().contains(part))).take(3).toList();
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF15345F), Color(0xFF10264A), Color(0xFF071735)]),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE8B943).withValues(alpha: .48)),
        boxShadow: [BoxShadow(color: const Color(0xFF3769B4).withValues(alpha: .18), blurRadius: 22, offset: const Offset(0, 7))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('عیب‌یابی هوشمند', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900)),
        const SizedBox(height: 4),
        const Text('برند، مدل دستگاه یا کد خطا را جستجو کنید', style: TextStyle(color: Color(0xFFB9C7E8), fontSize: 10)),
        const SizedBox(height: 12),
        TextField(
          controller: _controller,
          onChanged: (_) => setState(() {}),
          onSubmitted: widget.onSearch,
          textInputAction: TextInputAction.search,
          style: const TextStyle(color: Color(0xFF17213B), fontSize: 13, fontWeight: FontWeight.w600),
          decoration: InputDecoration(
            hintText: 'جستجوی برند، مدل یا کد خطا...',
            filled: true, fillColor: const Color(0xFFF6F8FF),
            prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF566DB4)),
            suffixIcon: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(onPressed: _listen, tooltip: 'جستجوی صوتی', icon: Icon(_listening ? Icons.mic_rounded : Icons.mic_none_rounded, color: _listening ? const Color(0xFFE05A73) : const Color(0xFF566DB4))),
              IconButton(onPressed: () => widget.onSearch(_controller.text.trim()), tooltip: 'جستجو', icon: const Icon(Icons.arrow_forward_rounded, color: Color(0xFF566DB4))),
            ]),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Color(0xFF91A8FF), width: 1.4)),
          ),
        ),
        if (matches.isNotEmpty) ...[
          const SizedBox(height: 8),
          for (final item in matches) InkWell(
            onTap: () { _controller.text = item; widget.onSearch(item); },
            borderRadius: BorderRadius.circular(10),
            child: Padding(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7), child: Row(children: [
              const Icon(Icons.bolt_rounded, size: 15, color: Color(0xFFB9C8FF)),
              const SizedBox(width: 7),
              Expanded(child: Text(item, style: const TextStyle(color: Color(0xFFE4EAFF), fontSize: 11))),
              const Icon(Icons.north_west_rounded, size: 13, color: Color(0xFF9EAFD8)),
            ])),
          ),
        ],
      ]),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  final String title;
  final String action;
  const _SectionHeading({required this.title, required this.action});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
    child: Row(children: [
      Expanded(child: Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800))),
      Text(action, style: TextStyle(color: champagne, fontSize: 10, fontWeight: FontWeight.w600)),
    ]),
  );
}

class _FeatureCard extends StatefulWidget {
  final Feature feature;
  final VoidCallback onTap;
  const _FeatureCard({required this.feature, required this.onTap});
  @override
  State<_FeatureCard> createState() => _FeatureCardState();
}

class _FeatureCardState extends State<_FeatureCard> {
  bool _pressed = false;
  @override
  Widget build(BuildContext context) => AnimatedScale(
    scale: _pressed ? .975 : 1,
    duration: const Duration(milliseconds: 130),
    curve: Curves.easeOut,
    child: Material(
    // Keep the cards navy in both themes; lift the light-theme shade slightly.
    color: _lightPalette ? const Color(0xFF1A2944) : const Color(0xFF10264A),
    borderRadius: BorderRadius.circular(18),
    child: InkWell(
      onTap: widget.onTap,
      onHighlightChanged: (value) => setState(() => _pressed = value),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: champagne.withValues(alpha: _lightPalette ? .36 : .28), width: 1.0),
          boxShadow: [
            // A cool navy-blue glow replaces the yellow cast in dark mode.
            BoxShadow(
              color: const Color(0xFF496A9A).withValues(alpha: _lightPalette ? .12 : .20),
              blurRadius: 15,
              spreadRadius: 0.4,
              offset: const Offset(0, 0),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: .14),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 39, height: 39,
              decoration: BoxDecoration(
                color: champagne.withValues(alpha: _lightPalette ? .15 : .10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(widget.feature.icon, color: champagne, size: 22),
            ),
            const Spacer(),
            Icon(Icons.arrow_outward_rounded, color: const Color(0xFFD8E2F2), size: 15),
          ]),
          const Spacer(),
          Text(widget.feature.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFFFFFFFF), fontSize: 12, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(widget.feature.tag, style: const TextStyle(color: Color(0xFFD3DEEF), fontSize: 10, fontWeight: FontWeight.w500)),
        ]),
      ),
    ),
    ),
  );
}

class _DatabaseStatusCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.fromLTRB(18, 11, 18, 0),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(16), border: Border.all(color: line)),
    child: Row(children: [
      Container(width: 38, height: 38, decoration: BoxDecoration(color: green.withValues(alpha: .12), borderRadius: BorderRadius.circular(12)), child: Icon(Icons.cloud_done_outlined, color: green)),
      const SizedBox(width: 11),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('ساختار آماده دریافت بانک آفلاین', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
        SizedBox(height: 4),
        Text('اطلاعات فنی پس از بررسی منبع بارگذاری می‌شوند.', style: TextStyle(color: softText, fontSize: 10)),
      ])),
      Icon(Icons.chevron_left_rounded, color: softText),
    ]),
  );
}


class ErrorSearchScreen extends StatefulWidget {
  final String? initialQuery;
  const ErrorSearchScreen({super.key, this.initialQuery});
  @override
  State<ErrorSearchScreen> createState() => _ErrorSearchScreenState();
}

class _ErrorSearchScreenState extends State<ErrorSearchScreen> {
  final controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    controller.text = widget.initialQuery ?? '';
  }
  final stt.SpeechToText _voiceSearch = stt.SpeechToText();
  bool _voiceSearchListening = false;

  Future<void> _startVoiceSearch() async {
    try {
      if (_voiceSearchListening) {
        await _voiceSearch.stop();
        if (mounted) setState(() => _voiceSearchListening = false);
        return;
      }
      final available = await _voiceSearch.initialize(
        onStatus: (status) {
          if (mounted) setState(() => _voiceSearchListening = status == 'listening');
        },
        onError: (error) {
          if (mounted) {
            setState(() => _voiceSearchListening = false);
            _message(context, 'جستجوی صوتی', 'تشخیص گفتار ناموفق بود: ${error.errorMsg}');
          }
        },
      );
      if (!available) {
        if (mounted) _message(context, 'جستجوی صوتی', 'سرویس تشخیص گفتار یا مجوز میکروفون در دسترس نیست. تنظیمات میکروفون و سرویس گفتار گوشی را بررسی کنید.');
        return;
      }
      if (mounted) setState(() => _voiceSearchListening = true);
      await _voiceSearch.listen(
        localeId: 'fa-IR',
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 4),
        onResult: (result) {
          if (!mounted) return;
          setState(() {
            controller.value = TextEditingValue(
              text: result.recognizedWords,
              selection: TextSelection.collapsed(offset: result.recognizedWords.length),
            );
          });
        },
      );
      if (mounted && !_voiceSearch.isListening) {
        setState(() => _voiceSearchListening = false);
        _message(context, 'جستجوی صوتی', 'ضبط شروع نشد؛ مجوز میکروفون و سرویس تشخیص گفتار را بررسی کنید.');
      }
    } catch (error) {
      if (mounted) {
        setState(() => _voiceSearchListening = false);
        _message(context, 'جستجوی صوتی', 'خطا در شروع میکروفون: $error');
      }
    }
  }

  @override
  void dispose() { controller.dispose(); _voiceSearch.stop(); super.dispose(); }

  bool _matches(Map<String, dynamic> item, String query) =>
      PackageYarData.matchesError(item, query);

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const _PageHeader(title: 'جستجوی کد خطا', subtitle: 'کد خطا، برند یا مدل دستگاه را وارد کنید.'),
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
        child: TextField(
          controller: controller,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'مثلاً E10 یا نام برند و مدل...',
            prefixIcon: Icon(Icons.search_rounded, color: champagne),
            suffixIcon: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(onPressed: _startVoiceSearch, tooltip: 'جستجوی صوتی فارسی', icon: Icon(_voiceSearchListening ? Icons.mic : Icons.mic_none_rounded, color: _voiceSearchListening ? const Color(0xFFB94C4C) : champagne)),
              IconButton(onPressed: () { controller.clear(); setState(() {}); }, icon: Icon(Icons.close_rounded, color: softText)),
            ]),
          ),
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => setState(() {}),
        ),
      ),
      Expanded(
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: PackageYarData.errorEntries(),
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
            if (snapshot.hasError) return Center(child: Text('بارگذاری بانک خطا ناموفق بود: ${snapshot.error}', textAlign: TextAlign.center));
            final query = controller.text.trim();
            if (query.isEmpty) return Center(child: Padding(padding: const EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 76, height: 76, decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(24)), child: Icon(Icons.manage_search_rounded, color: champagne, size: 38)),
              const SizedBox(height: 17),
              const Text('جستجو در بانک آفلاین کدهای خطا', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
              const SizedBox(height: 7),
              Text('${snapshot.data!.length} رکورد در بانک فعلی بارگذاری شده است. کد، برند یا مدل را وارد کنید.', textAlign: TextAlign.center, style: TextStyle(color: softText, fontSize: 11, height: 1.8)),
            ])));
            final results = snapshot.data!.where((item) => _matches(item, query)).toList();
            if (results.isEmpty) return Center(child: Text('برای «$query» نتیجه‌ای در بانک فعلی پیدا نشد.', style: TextStyle(color: softText)));
            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
              itemCount: results.length,
              itemBuilder: (context, index) => _ErrorRecordCard(item: results[index]),
            );
          },
        ),
      ),
    ]),
  );
}

class _ErrorRecordCard extends StatelessWidget {
  final Map<String, dynamic> item;
  const _ErrorRecordCard({required this.item});

  void _showCommunitySourceInfo(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: .62),
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: panel2.withValues(alpha: .94),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: errorAccent.withValues(alpha: .55), width: 1.1),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .28), blurRadius: 28, offset: const Offset(0, 12))],
              ),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const Icon(Icons.info_outline_rounded, color: errorAccent, size: 23),
                  const SizedBox(width: 9),
                  const Expanded(child: Text('درباره منبع و اعتبار این اطلاعات', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14))),
                  IconButton(onPressed: () => Navigator.of(dialogContext).pop(), icon: Icon(Icons.close_rounded, color: softText)),
                ]),
                const SizedBox(height: 8),
                const Text(
                  'این اطلاعات از فایل‌های آموزشی و تعمیرکاری، تجربه‌ها و منابع غیررسمی گردآوری شده است. دفترچه رسمی سازنده برای همین مدل و همین کد، آن را به‌طور مستقل تأیید نکرده است.',
                  style: TextStyle(color: Color(0xFFFFC1B8), fontSize: 12, height: 1.9),
                  textAlign: TextAlign.justify,
                ),
                const SizedBox(height: 10),
                Text(
                  'ممکن است معنی کد یا روش رفع ایراد با نسخه برد، ظرفیت یا سری ساخت تفاوت داشته باشد. پیش از تعمیر، مدل و نسخه برد را تطبیق دهید. در بخش گاز، احتراق، دودکش، فن و مدارهای ایمنی فقط سرویسکار مجاز اقدام کند.',
                  style: TextStyle(color: softText, fontSize: 11, height: 1.9),
                  textAlign: TextAlign.justify,
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(color: errorAccent.withValues(alpha: .10), borderRadius: BorderRadius.circular(13)),
                  child: const Text('این برچسب یعنی «مرجع کمکی غیررسمی»؛ نه تأیید کارخانه و نه تضمین قطعی‌بودن عیب یا تعمیر.', style: TextStyle(color: errorAccent, fontSize: 10, height: 1.8, fontWeight: FontWeight.w700)),
                ),
                const SizedBox(height: 12),
                Align(alignment: Alignment.centerLeft, child: TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: const Text('متوجه شدم'))),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final models = ((item['compatible_models'] as List?) ?? (item['models'] as List?) ?? const []).join('، ');
    final causes = (item['possible_causes'] as List? ?? const []).cast<Object>();
    final checks = (item['safe_checks'] as List? ?? const []).cast<Object>();
    final status = (item['status'] ?? '').toString();
    final verified = status.startsWith('verified');
    final community = status == 'community_reference';
    final repairDetails = [
      item['repair_guidance'],
      item['repair_explanation'],
      item['repair_steps'],
      item['solution'],
    ]
        .where((value) => value != null && value.toString().trim().isNotEmpty)
        .map((value) => value is List
            ? value.map((step) => step.toString().trim()).where((step) => step.isNotEmpty).join('\\n')
            : value.toString().trim())
        .where((value) => value.isNotEmpty)
        .join('\\n\\n');
    final statusLabel = status == 'verified_from_official_manual' ? 'دفترچه سازنده' : status == 'verified' ? 'منبع رسمی' : community ? 'منابع تعمیرکاری' : status == 'needs_review' ? 'نیازمند بررسی' : 'وضعیت نامشخص';
    return Container(
      margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(17), border: Border.all(color: line)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Expanded(child: Text('${item['brand'] ?? ''}  •  ${item['code'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14))),
          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: verified ? green.withValues(alpha: .13) : softText.withValues(alpha: .10), borderRadius: BorderRadius.circular(20)), child: Text(statusLabel, style: TextStyle(color: verified ? green : softText, fontSize: 9)))
        ]),
        if ((item['family'] ?? '').toString().isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text(item['family'].toString(), style: TextStyle(color: softText, fontSize: 10))),
        if ((item['led_green'] ?? item['led_red'] ?? item['lock_state']) != null) Padding(padding: const EdgeInsets.only(top: 7), child: Text('چراغ سبز: ${item['led_green'] ?? '—'}  |  چراغ قرمز: ${item['led_red'] ?? '—'}  |  وضعیت: ${item['lock_state'] ?? '—'}', style: TextStyle(color: softText, fontSize: 10, height: 1.6))),
        const SizedBox(height: 9), Text((item['summary'] ?? '').toString(), maxLines: 4, overflow: TextOverflow.ellipsis, style: TextStyle(color: softText, fontSize: 11, height: 1.7, fontWeight: FontWeight.w500)),
        _ComponentReferenceGallery(item: item),
        if (models.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text('مدل‌های مرجع: $models', style: TextStyle(color: softText, fontSize: 10))),
        if (causes.isNotEmpty) ...[const SizedBox(height: 10), const Text('علت‌های احتمالی', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)), for (final c in causes.take(3)) Padding(padding: const EdgeInsets.only(top: 4), child: Text('• $c', style: TextStyle(color: softText, fontSize: 10, height: 1.6)))],
        if (checks.isNotEmpty) ...[const SizedBox(height: 10), const Text('بررسی‌های اولیه', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)), for (final c in checks.take(3)) Padding(padding: const EdgeInsets.only(top: 4), child: Text('• $c', style: TextStyle(color: softText, fontSize: 10, height: 1.5)))],
        if ((item['safety'] ?? '').toString().isNotEmpty) Container(width: double.infinity, margin: const EdgeInsets.only(top: 11), padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: const Color(0xFF9B3D3D).withValues(alpha: .12), borderRadius: BorderRadius.circular(11)), child: Text('هشدار ایمنی: ${item['safety']}', style: const TextStyle(color: Color(0xFFE7A4A4), fontSize: 10, height: 1.7))),
        if (((item['source_title'] ?? item['source']) ?? '').toString().isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text('منبع: ${item['source_title'] ?? item['source']} • ${item['source_page'] ?? ''}', style: TextStyle(color: softText, fontSize: 9, height: 1.6))),
        if ((item['source_variants'] as List? ?? const []).length > 1) Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text('این کد در هر دو منبع ثبت شده؛ متن کامل‌تر نمایش داده شده و نسخه‌های دیگر نیز حفظ شده‌اند.', style: TextStyle(color: softText, fontSize: 9, height: 1.6)),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: champagne.withValues(alpha: .07),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: champagne.withValues(alpha: .35)),
          ),
          child: Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: const EdgeInsets.only(bottom: 8),
              collapsedIconColor: softText,
              iconColor: champagne,
              title: Row(children: [
                Icon(Icons.build_circle_outlined, color: champagne, size: 18),
                const SizedBox(width: 7),
                const Expanded(child: Text('توضیحات تعمیر و رفع ایراد', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12))),
              ]),
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    repairDetails.isNotEmpty
                        ? repairDetails
                        : 'روش تعمیر اختصاصی این کد هنوز در بانک ثبت نشده است. برای جلوگیری از دستور اشتباه، راهنمای مستند همین برند و مدل لازم است.',
                    maxLines: 12,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: softText, fontSize: 10, height: 1.8),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (community) Padding(
          padding: const EdgeInsets.only(top: 9),
          child: Align(alignment: Alignment.centerRight, child: OutlinedButton.icon(
            onPressed: () => _showCommunitySourceInfo(context),
            icon: const Icon(Icons.info_outline_rounded, size: 16),
            label: const Text('درباره منبع و اعتبار'),
            style: OutlinedButton.styleFrom(foregroundColor: errorAccent, side: BorderSide(color: errorAccent.withValues(alpha: .5)), visualDensity: VisualDensity.compact, textStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700)),
          )),
        ),
      ]),
    );
  }
}


Widget _emptyComponentPhoto(String view) => Container(
  width: double.infinity,
  color: panel,
  padding: const EdgeInsets.all(5),
  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    Icon(Icons.add_photo_alternate_outlined, color: champagne.withValues(alpha: .75), size: 25),
    const SizedBox(height: 6),
    Text(view, style: TextStyle(color: softText, fontSize: 9)),
    const SizedBox(height: 3),
    Text('تصویر در آینده', style: TextStyle(color: softText, fontSize: 8)),
  ]),
);

/// Component photo slots are intentionally present before real photographs are supplied.
/// Add verified images under assets/components/<component-id>/<view>.jpg and update
/// the asset map below; never substitute a generic photo for a model-specific part.
class _ComponentReferenceGallery extends StatelessWidget {
  final Map<String, dynamic> item;
  const _ComponentReferenceGallery({required this.item});

  static const Map<String, List<String>> _aliases = {
    'flow_switch': ['فلوسوئیچ', 'فلوسوییچ', 'فلومتر', 'فلومتر آب', 'سنسور جریان آب', 'فلوسوئیچ آب'],
    'pump': ['پمپ', 'پمپ سیرکول', 'پمپ سیرکولاسیون', 'پمپ آب'],
    'fan': ['فن', 'موتور فن', 'فن دودکش', 'فن تخلیه'],
    'gas_valve': ['شیر گاز', 'والو گاز', 'بوبین گاز', 'استپ موتور گاز'],
    'ntc_sensor': ['ntc', 'ان تی سی', 'سنسور ntc', 'سنسور دما', 'ترمیستور'],
    'heat_exchanger': ['مبدل', 'مبدل حرارتی', 'مبدل اصلی', 'مبدل ثانویه'],
    'expansion_vessel': ['منبع انبساط', 'منبع تحت فشار', 'دیافراگم منبع'],
    'pcb': ['برد', 'برد الکترونیک', 'برد کنترل', 'برد اصلی', 'برد پکیج'],
    'ignition_electrode': ['الکترود', 'جرقه زن', 'جرقهزن', 'الکترود جرقه'],
    'flame_sensor': ['یون', 'یونایز', 'آیونایز', 'سنسور شعله', 'الکترود تشخیص شعله'],
    'pressure_sensor': ['پرشر', 'پرشر سوئیچ', 'پرشرسوئیچ', 'سنسور فشار'],
    'air_pressure_switch': ['پرشر هوا', 'پرشر دود', 'سوئیچ فشار هوا'],
    'safety_thermostat': ['ترموستات حد', 'ترموستات ایمنی', 'کلید حرارتی'],
    'relief_valve': ['شیر اطمینان', 'سوپاپ اطمینان', 'شیر سه بار'],
    'three_way_valve': ['شیر سه راهه', 'شیر سه‌راهه', 'موتور شیر سه راهه', 'موتور سه راهه'],
    'automatic_air_vent': ['هواگیر اتومات', 'ایرونت', 'شیر هواگیری اتومات'],
    'bypass_valve': ['بای پاس', 'بای‌پس', 'شیر بای پس'],
    'water_pressure_gauge': ['مانومتر', 'گیج فشار', 'فشارسنج'],
    'filling_valve': ['شیر پرکن', 'دسته پرکن', 'ولو پرکن'],
    'filter': ['فیلتر', 'صافی', 'فیلتر برگشت'],
    'water_flow_sensor': ['سنسور آب', 'فلوسنسور', 'توربین آب'],
    'burner': ['مشعل', 'برنر', 'صفحه مشعل'],
    'combustion_chamber': ['محفظه احتراق', 'درب محفظه احتراق'],
    'electrode_cable': ['کابل جرقه', 'سیم جرقه', 'وایر جرقه'],
    'transformer': ['ترانس', 'ترانس جرقه', 'ترانسفورمر'],
    'gas_nozzle': ['ژیگلور', 'نازل گاز', 'اوریفیس'],
    'drain_valve': ['شیر تخلیه', 'تخلیه آب'],
    'temperature_sensor': ['سنسور شوفاژ', 'سنسور آبگرم', 'حسگر دما'],
    'coaxial_flue': ['دودکش', 'فلue', 'کواکسیال'],
  };

  static const Map<String, String> _names = {
    'flow_switch': 'فلوسوئیچ / فلومتر', 'pump': 'پمپ سیرکولاسیون', 'fan': 'فن',
    'gas_valve': 'شیر گاز', 'ntc_sensor': 'سنسور NTC', 'heat_exchanger': 'مبدل حرارتی',
    'expansion_vessel': 'منبع انبساط', 'pcb': 'برد الکترونیکی',
    'ignition_electrode': 'الکترود جرقه‌زن', 'flame_sensor': 'الکترود یون / تشخیص شعله',
    'pressure_sensor': 'پرشر سوئیچ', 'air_pressure_switch': 'پرشر هوا / دود',
    'safety_thermostat': 'ترموستات حد', 'relief_valve': 'شیر اطمینان',
    'three_way_valve': 'شیر سه‌راهه', 'automatic_air_vent': 'هواگیر اتوماتیک',
    'bypass_valve': 'شیر بای‌پس', 'water_pressure_gauge': 'مانومتر',
    'filling_valve': 'شیر پرکن', 'filter': 'فیلتر و صافی', 'water_flow_sensor': 'سنسور جریان آب',
    'burner': 'مشعل', 'combustion_chamber': 'محفظه احتراق', 'electrode_cable': 'کابل جرقه',
    'transformer': 'ترانس جرقه', 'gas_nozzle': 'ژیگلور', 'drain_valve': 'شیر تخلیه',
    'temperature_sensor': 'سنسور دما', 'coaxial_flue': 'دودکش',
  };

  static const List<String> _views = ['نمای روبه‌رو', 'نمای پشت', 'نمای بغل', 'سوکت و اتصالات'];

  @override
  Widget build(BuildContext context) {
    final source = [
      item['summary'], item['solution'], item['safety'], item['family'],
      item['description_original'], ...(item['possible_causes'] as List? ?? const []),
      ...(item['safe_checks'] as List? ?? const []),
    ].join(' ').toString().toLowerCase();
    final matched = _aliases.entries.where((entry) => entry.value.any((alias) => source.contains(alias.toLowerCase()))).map((e) => e.key).toSet().toList();
    final componentIds = matched.isEmpty ? <String>['__pending__'] : matched;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(color: panel2.withValues(alpha: .55), borderRadius: BorderRadius.circular(13), border: Border.all(color: champagne.withValues(alpha: .24))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Icon(Icons.photo_library_outlined, color: champagne, size: 17), const SizedBox(width: 7), const Expanded(child: Text('تصاویر مرجع قطعات مرتبط', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800))), Text(matched.isEmpty ? 'نیازمند شناسایی' : '${matched.length} قطعه', style: TextStyle(color: softText, fontSize: 9))]),
        const SizedBox(height: 5),
        Text('برای هر قطعه چهار زاویه در نظر گرفته شده است؛ تصاویر واقعی و تأییدشده به‌تدریج اضافه می‌شوند.', style: TextStyle(color: softText, fontSize: 9, height: 1.6)),
        const SizedBox(height: 9),
        for (final id in componentIds) ...[
          Text(id == '__pending__' ? 'قطعه مرتبط با این ایراد' : (_names[id] ?? id), style: TextStyle(color: champagne, fontSize: 10, fontWeight: FontWeight.w700)),
          if (id == '__pending__') Padding(padding: const EdgeInsets.only(bottom: 6), child: Text('پس از تکمیل تشخیص قطعه، تصاویر همان قطعه در همین قسمت نمایش داده می‌شود.', style: TextStyle(color: softText, fontSize: 9))),
          const SizedBox(height: 7),
          SizedBox(height: 104, child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _views.length,
            separatorBuilder: (_, __) => const SizedBox(width: 7),
            itemBuilder: (context, index) => Container(
              width: 112,
              decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(10), border: Border.all(color: line)),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: Duration(milliseconds: 420 + (index * 70)),
                  curve: Curves.easeOutCubic,
                  builder: (context, opacity, child) => Opacity(opacity: opacity, child: child),
                  child: id == '__pending__'
                      ? _emptyComponentPhoto(_views[index])
                      : Image.asset('assets/components/$id/${['front', 'back', 'side', 'connectors'][index]}.jpg', fit: BoxFit.cover,
                          errorBuilder: (context, error, stack) => _emptyComponentPhoto(_views[index])),
                ),
              ),
            ),
          )),
          const SizedBox(height: 10),
        ],
      ]),
    );
  }
}

class RepairHistoryStore {
  static const _key = 'packageyar_repair_history_v1';

  static Future<List<Map<String, dynamic>>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List;
      return decoded.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> save(List<Map<String, dynamic>> rows) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(rows));
  }

  static Future<void> add(Map<String, dynamic> record) async {
    final rows = await load();
    rows.insert(0, record);
    await save(rows);
  }

  static Future<void> remove(String id) async {
    final rows = await load();
    rows.removeWhere((row) => row['id'] == id);
    await save(rows);
  }
}

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late Future<List<Map<String, dynamic>>> _records;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() => _records = RepairHistoryStore.load();

  Future<void> _addRecord() async {
    final created = await Navigator.of(context).push<bool>(
      _softPageRoute(builder: (_) => const RepairReportFormScreen()),
    );
    if (created == true && mounted) setState(_reload);
  }

  Future<void> _deleteRecord(String id) async {
    await RepairHistoryStore.remove(id);
    if (mounted) setState(_reload);
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const _PageHeader(title: 'سوابق تعمیرات', subtitle: 'گزارش‌ها به‌صورت آفلاین روی همین دستگاه ذخیره می‌شوند.'),
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
        child: Row(children: [
          const Expanded(child: Text('پرونده‌های من', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold))),
          FilledButton.icon(
            onPressed: _addRecord,
            icon: const Icon(Icons.add, size: 17),
            label: const Text('ثبت تعمیر', style: TextStyle(fontSize: 11)),
            style: FilledButton.styleFrom(backgroundColor: champagne, foregroundColor: ink),
          ),
        ]),
      ),
      Expanded(child: FutureBuilder<List<Map<String, dynamic>>>(
        future: _records,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
          final rows = snapshot.data ?? const <Map<String, dynamic>>[];
          if (rows.isEmpty) return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.folder_open_rounded, color: champagne, size: 54),
            const SizedBox(height: 13),
            const Text('هنوز گزارشی ثبت نشده است', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text('با زدن «ثبت تعمیر»، اولین پرونده را ایجاد کنید.', style: TextStyle(color: softText, fontSize: 11)),
          ]));
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 22),
            itemCount: rows.length,
            itemBuilder: (context, index) {
              final row = rows[index];
              final customer = (row['customer'] ?? '').toString();
              final model = (row['model'] ?? '').toString();
              final date = (row['date'] ?? '').toString();
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(16), border: Border.all(color: line)),
                child: Material(color: Colors.transparent, child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                  leading: Container(width: 42, height: 42, decoration: BoxDecoration(color: champagne.withValues(alpha: .13), borderRadius: BorderRadius.circular(13)), child: Icon(Icons.build_circle_outlined, color: champagne)),
                  title: Text(customer.isEmpty ? 'مشتری ثبت‌نشده' : customer, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  subtitle: Padding(padding: const EdgeInsets.only(top: 5), child: Text([if (model.isNotEmpty) model, if (date.isNotEmpty) date, (row['issue'] ?? '').toString()].join(' • '), maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: softText, fontSize: 10, height: 1.6))),
                  trailing: IconButton(tooltip: 'حذف پرونده', onPressed: () => _confirmDelete(row['id'].toString()), icon: Icon(Icons.delete_outline_rounded, color: softText)),
                  onTap: () => _showRecord(row),
                )),
              );
            },
          );
        },
      )),
    ]),
  );

  Future<void> _confirmDelete(String id) async {
    final ok = await showDialog<bool>(context: context, builder: (context) => AlertDialog(
      title: const Text('حذف پرونده'),
      content: const Text('این گزارش از حافظه همین دستگاه حذف شود؟'),
      actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('انصراف')), FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('حذف'))],
    ));
    if (ok == true) _deleteRecord(id);
  }

  void _showRecord(Map<String, dynamic> row) {
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: panel, builder: (context) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 30),
      child: Directionality(textDirection: TextDirection.rtl, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text((row['customer'] ?? 'پرونده تعمیر').toString(), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
        const SizedBox(height: 14),
        for (final pair in <String, String>{'تاریخ': 'date', 'شماره تماس': 'phone', 'برند و مدل': 'model', 'شرح ایراد': 'issue', 'اقدام انجام‌شده': 'work', 'قطعات مصرفی': 'parts', 'هزینه': 'cost', 'توضیحات': 'notes'}.entries)
          if ((row[pair.value] ?? '').toString().trim().isNotEmpty) Padding(padding: const EdgeInsets.only(bottom: 9), child: Text('${pair.key}: ${row[pair.value]}', style: const TextStyle(fontSize: 12, height: 1.6))),
      ])),
    ));
  }
}

class RepairReportFormScreen extends StatefulWidget {
  const RepairReportFormScreen({super.key});
  @override
  State<RepairReportFormScreen> createState() => _RepairReportFormScreenState();
}

class _RepairReportFormScreenState extends State<RepairReportFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _customer = TextEditingController();
  final _phone = TextEditingController();
  final _model = TextEditingController();
  final _issue = TextEditingController();
  final _work = TextEditingController();
  final _parts = TextEditingController();
  final _cost = TextEditingController();
  final _notes = TextEditingController();
  DateTime _date = DateTime.now();

  @override
  void dispose() {
    for (final c in [_customer, _phone, _model, _issue, _work, _parts, _cost, _notes]) { c.dispose(); }
    super.dispose();
  }

  String get _dateText => '${_date.year}/${_date.month.toString().padLeft(2, '0')}/${_date.day.toString().padLeft(2, '0')}';

  Future<void> _pickDate() async {
    final picked = await showDatePicker(context: context, initialDate: _date, firstDate: DateTime(2020), lastDate: DateTime(2100), helpText: 'تاریخ انجام تعمیر');
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    await RepairHistoryStore.add({
      'id': id, 'date': _dateText, 'customer': _customer.text.trim(), 'phone': _phone.text.trim(),
      'model': _model.text.trim(), 'issue': _issue.text.trim(), 'work': _work.text.trim(),
      'parts': _parts.text.trim(), 'cost': _cost.text.trim(), 'notes': _notes.text.trim(),
    });
    if (mounted) Navigator.pop(context, true);
  }

  Widget _field(String label, TextEditingController controller, {int lines = 1, TextInputType? keyboard, bool required = false}) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: controller, maxLines: lines, keyboardType: keyboard,
      decoration: InputDecoration(labelText: label),
      validator: required ? (value) => (value == null || value.trim().isEmpty) ? 'این فیلد الزامی است.' : null : null,
    ),
  );

  @override
  Widget build(BuildContext context) => Directionality(textDirection: TextDirection.rtl, child: Scaffold(
    appBar: AppBar(title: const Text('ثبت گزارش تعمیر')),
    body: SafeArea(child: Form(key: _formKey, child: ListView(padding: const EdgeInsets.all(18), children: [
      Text('اطلاعات پرونده', style: TextStyle(color: champagne, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      OutlinedButton.icon(onPressed: _pickDate, icon: const Icon(Icons.calendar_month_outlined), label: Text('تاریخ تعمیر: $_dateText')),
      const SizedBox(height: 12),
      _field('نام مشتری', _customer, required: true),
      _field('شماره تماس', _phone, keyboard: TextInputType.phone),
      _field('برند و مدل پکیج', _model),
      _field('شرح ایراد و نشانه‌ها', _issue, lines: 3, required: true),
      _field('اقدام تعمیراتی انجام‌شده', _work, lines: 3),
      _field('قطعات مصرفی', _parts, lines: 2),
      _field('هزینه تعمیر (تومان)', _cost, keyboard: TextInputType.number),
      _field('توضیحات تکمیلی', _notes, lines: 3),
      const SizedBox(height: 8),
      FilledButton.icon(onPressed: _save, icon: const Icon(Icons.save_outlined), label: const Text('ذخیره آفلاین گزارش'), style: FilledButton.styleFrom(backgroundColor: champagne, foregroundColor: ink, padding: const EdgeInsets.symmetric(vertical: 15))),
      const SizedBox(height: 8),
      Text('گزارش فقط روی همین گوشی ذخیره می‌شود و هنوز با حساب کاربری یا فضای ابری همگام‌سازی نمی‌شود.', textAlign: TextAlign.center, style: TextStyle(color: softText, fontSize: 10, height: 1.6)),
    ]))),
  ));
}

class ProfileScreen extends StatelessWidget {
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeChanged;
  const ProfileScreen({super.key, required this.themeMode, required this.onThemeChanged});
  @override
  Widget build(BuildContext context) => SafeArea(
    child: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
      const _PageHeader(title: 'پروفایل و تنظیمات', subtitle: 'مدیریت حساب کاربری و اشتراک'),
      Container(
        margin: const EdgeInsets.fromLTRB(18, 8, 18, 18),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [Color(0xFF17253E), panel]),
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: line),
        ),
        child: Row(children: [
          Container(width: 52, height: 52, decoration: BoxDecoration(color: champagne.withValues(alpha: .15), borderRadius: BorderRadius.circular(17)), child: Icon(Icons.person_rounded, color: champagne, size: 29)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('کاربر پکیج‌یار', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
            SizedBox(height: 4),
            Text('برای تکمیل پروفایل وارد شوید', style: TextStyle(color: softText, fontSize: 10)),
          ])),
          TextButton(onPressed: () => _message(context, 'ورود به حساب', 'صفحات ورود با موبایل، کد تأیید و تکمیل پروفایل در مرحله بعد ساخته می‌شوند.'), child: Text('ورود', style: TextStyle(color: champagne))),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(17), border: Border.all(color: champagne.withValues(alpha: .3))),
          child: Row(children: [
            Icon(Icons.workspace_premium_rounded, color: champagne, size: 30),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('اشتراک حرفه‌ای', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              SizedBox(height: 4),
              Text('دسترسی کامل به ابزارها و بانک تخصصی', style: TextStyle(color: softText, fontSize: 10)),
            ])),
            TextButton(onPressed: () => _message(context, 'اشتراک حرفه‌ای', 'صفحه معرفی پلن‌ها و پرداخت در مرحله بعدی اضافه می‌شود.'), child: Text('مشاهده', style: TextStyle(color: champagne))),
          ]),
        ),
      ),
      const SizedBox(height: 18),
      _ProfileGroup(title: 'حساب کاربری', items: [
        _ProfileItem('ویرایش پروفایل', Icons.manage_accounts_outlined),
        _ProfileItem('امنیت و دستگاه‌ها', Icons.security_outlined),
      ]),
      _ThemeModeTile(themeMode: themeMode, onChanged: onThemeChanged),
      _ProfileGroup(title: 'تنظیمات و پشتیبانی', items: [
        _ProfileItem('تنظیمات برنامه', Icons.settings_outlined),
        _ProfileItem('به‌روزرسانی برنامه', Icons.system_update_alt_rounded),
        _ProfileItem('درباره پکیج‌یار', Icons.info_outline_rounded),
      ]),
      _ProfileGroup(title: 'مدیریت محتوا', items: [
        _ProfileItem('پنل مدیریت بانک اطلاعاتی', Icons.admin_panel_settings_outlined),
        _ProfileItem('انتشار نسخه محتوا', Icons.cloud_upload_outlined),
      ]),
    ]),
  );
}

class _ThemeModeTile extends StatelessWidget {
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onChanged;
  const _ThemeModeTile({required this.themeMode, required this.onChanged});

  String get _label {
    switch (themeMode) {
      case ThemeMode.light: return 'روشن';
      case ThemeMode.dark: return 'تاریک';
      case ThemeMode.system: return 'خودکار (تنظیم گوشی)';
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(16), border: Border.all(color: line)),
      child: Row(children: [
        Icon(Icons.palette_outlined, color: champagne),
        const SizedBox(width: 12),
        const Expanded(child: Text('حالت نمایش', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700))),
        PopupMenuButton<ThemeMode>(
          tooltip: 'انتخاب حالت نمایش',
          initialValue: themeMode,
          onSelected: onChanged,
          color: panel,
          itemBuilder: (_) => const [
            PopupMenuItem(value: ThemeMode.light, child: Text('روشن')),
            PopupMenuItem(value: ThemeMode.dark, child: Text('تاریک')),
            PopupMenuItem(value: ThemeMode.system, child: Text('خودکار (تنظیم گوشی)')),
          ],
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(_label, style: TextStyle(color: champagne, fontSize: 11, fontWeight: FontWeight.w700)),
            const SizedBox(width: 4),
            Icon(Icons.expand_more_rounded, color: champagne, size: 18),
          ]),
        ),
      ]),
    ),
  );
}

class _ProfileGroup extends StatelessWidget {
  final String title;
  final List<_ProfileItem> items;
  const _ProfileGroup({required this.title, required this.items});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.only(right: 3, bottom: 8), child: Text(title, style: TextStyle(color: softText, fontSize: 11, fontWeight: FontWeight.bold))),
      Container(
        decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(16), border: Border.all(color: line)),
        child: Column(children: [
          for (int i = 0; i < items.length; i++) ...[
            Material(color: Colors.transparent, child: ListTile(
              dense: true,
              leading: Icon(items[i].icon, color: champagne, size: 21),
              title: Text(items[i].title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              trailing: Icon(Icons.chevron_left_rounded, color: softText, size: 19),
              onTap: () => _message(context, items[i].title, 'این بخش در مرحله تکمیل اسکلت اپلیکیشن فعال می‌شود.'),
            )),
            if (i != items.length - 1) Divider(height: 1, indent: 52, endIndent: 12, color: line),
          ],
        ]),
      ),
    ]),
  );
}

class _ProfileItem {
  final String title;
  final IconData icon;
  const _ProfileItem(this.title, this.icon);
}

class _PageHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  const _PageHeader({required this.title, required this.subtitle});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 21, 20, 13),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
      const SizedBox(height: 5),
      Text(subtitle, style: TextStyle(color: softText, fontSize: 11)),
    ]),
  );
}

class FeatureScreen extends StatelessWidget {
  final Feature feature;
  const FeatureScreen({super.key, required this.feature});

  @override
  Widget build(BuildContext context) => _ModuleLandingScreen(feature: feature);
}

class _ModuleEntry {
  final String title;
  final String subtitle;
  final IconData icon;
  const _ModuleEntry(this.title, this.subtitle, this.icon);
}

class _ModuleLandingScreen extends StatelessWidget {
  final Feature feature;
  const _ModuleLandingScreen({super.key, required this.feature});

  List<_ModuleEntry> get entries {
    switch (feature.tag) {
      case 'عیب‌یابی':
        return const [
          _ModuleEntry('انتخاب برند', 'تعیین سازنده دستگاه', Icons.grid_view_rounded),
          _ModuleEntry('انتخاب مدل', 'انتخاب مدل و نسل دستگاه', Icons.devices_other_rounded),
          _ModuleEntry('انتخاب نشانه خرابی', 'شرح علائم مشاهده‌شده', Icons.troubleshoot_rounded),
          _ModuleEntry('نتیجه عیب‌یابی', 'علت‌های احتمالی و مسیر بررسی', Icons.fact_check_outlined),
          _ModuleEntry('راهنمای بررسی مرحله‌ای', 'ثبت نتیجه هر مرحله', Icons.checklist_rounded),
        ];
      case 'بانک دستگاه‌ها':
        return const [
          _ModuleEntry('بانک برندها', 'فهرست سازندگان پکیج', Icons.grid_view_rounded),
          _ModuleEntry('مدل‌های هر برند', 'مدل، ظرفیت و نسل دستگاه', Icons.devices_rounded),
          _ModuleEntry('کدهای خطای دستگاه', 'خطاها بر اساس برند و مدل', Icons.error_outline_rounded),
          _ModuleEntry('مشخصات فنی', 'اطلاعات و مستندات هر مدل', Icons.article_outlined),
        ];
      case 'قطعات':
        return const [
          _ModuleEntry('دسته‌بندی قطعات', 'قطعات مکانیکی، برقی و کنترلی', Icons.category_outlined),
          _ModuleEntry('شناخت قطعه', 'ساختار و وظیفه قطعه', Icons.precision_manufacturing_outlined),
          _ModuleEntry('روش تست و اندازه‌گیری', 'شرایط و ابزار آزمون', Icons.electrical_services_outlined),
          _ModuleEntry('عیب‌یابی و تعویض', 'نشانه‌ها و نکات سرویس', Icons.handyman_outlined),
        ];
      case 'تعمیر برد':
        return const [
          _ModuleEntry('بانک بردها', 'بردهای مرتبط با برند و مدل', Icons.memory_rounded),
          _ModuleEntry('نقشه و شماتیک', 'نقشه‌ها و مسیرهای مدار', Icons.schema_outlined),
          _ModuleEntry('شناخت قطعات برد', 'قطعات و بخش‌های الکترونیکی', Icons.developer_board_outlined),
          _ModuleEntry('راهنمای تعمیر', 'فرآیند بررسی و تعمیر ایمن', Icons.build_circle_outlined),
        ];
      case 'آموزش':
        return const [
          _ModuleEntry('آموزش‌های پایه', 'مفاهیم و اصول کار پکیج', Icons.school_outlined),
          _ModuleEntry('آموزش سرویس', 'بازدید و نگهداری دوره‌ای', Icons.cleaning_services_outlined),
          _ModuleEntry('آموزش تعمیرات', 'آموزش‌های تخصصی مرحله‌ای', Icons.handyman_outlined),
          _ModuleEntry('ویدئوها و تصاویر', 'محتوای چندرسانه‌ای آموزشی', Icons.play_circle_outline_rounded),
        ];
      case 'ابزار':
        return const [
          _ModuleEntry('محاسبات کاربردی', 'ابزارهای محاسباتی تعمیرکار', Icons.calculate_outlined),
          _ModuleEntry('ابزار اندازه‌گیری', 'راهنمای استفاده از ابزارها', Icons.speed_rounded),
          _ModuleEntry('تبدیل واحدها', 'واحدهای متداول فنی', Icons.swap_horiz_rounded),
          _ModuleEntry('جدول‌های مرجع', 'جداول و مقادیر مستند', Icons.table_chart_outlined),
        ];
      case 'ذخیره‌ها':
        return const [
          _ModuleEntry('خطاهای ذخیره‌شده', 'کدها و راهنماهای نشان‌شده', Icons.bookmark_added_outlined),
          _ModuleEntry('آموزش‌های ذخیره‌شده', 'مطالب منتخب شما', Icons.video_library_outlined),
          _ModuleEntry('قطعات منتخب', 'دسترسی سریع به قطعات', Icons.build_outlined),
        ];
      case 'گزارش کار':
        return const [
          _ModuleEntry('ثبت تعمیر جدید', 'ساخت پرونده سرویس', Icons.note_add_outlined),
          _ModuleEntry('اطلاعات مشتری', 'مشخصات و راه تماس', Icons.person_search_outlined),
          _ModuleEntry('شرح ایراد و اقدامات', 'ثبت عیب، کار انجام‌شده و نتیجه', Icons.edit_note_rounded),
          _ModuleEntry('گزارش‌های قبلی', 'جستجو و مشاهده سوابق', Icons.history_rounded),
        ];
      case 'اندازه‌گیری':
        return const [
          _ModuleEntry('مولتی‌متر', 'راهنمای انتخاب حالت و اندازه‌گیری', Icons.electrical_services_outlined),
          _ModuleEntry('ابزارهای فشارسنجی', 'معرفی ابزار و کاربرد', Icons.speed_rounded),
          _ModuleEntry('جدول مقادیر مرجع', 'مقادیر مستند بر اساس قطعه', Icons.table_chart_outlined),
          _ModuleEntry('نکات ایمنی', 'اصول کار ایمن با تجهیزات', Icons.health_and_safety_outlined),
        ];
      case 'مستندات':
        return const [
          _ModuleEntry('دفترچه‌های راهنما', 'مستندات سازندگان', Icons.menu_book_outlined),
          _ModuleEntry('نقشه‌های فنی', 'نقشه و دیاگرام دستگاه', Icons.account_tree_outlined),
          _ModuleEntry('برگه‌های اطلاعات قطعه', 'دیتاشیت و مشخصات قطعات', Icons.description_outlined),
          _ModuleEntry('منابع و مراجع', 'منبع و تاریخ اعتبار هر مطلب', Icons.source_outlined),
        ];
      case 'مدیریت محتوا':
        return const [
          _ModuleEntry('ورود اطلاعات بانک', 'ورود برند، مدل، خطا و راهکار', Icons.input_rounded),
          _ModuleEntry('بررسی و تأیید داده‌ها', 'کنترل منبع و صحت محتوا', Icons.fact_check_outlined),
          _ModuleEntry('مدیریت نسخه‌ها', 'انتشار به‌روزرسانی بانک', Icons.cloud_upload_outlined),
          _ModuleEntry('پشتیبان‌گیری و بازیابی', 'مدیریت نسخه آفلاین', Icons.backup_outlined),
        ];
      default:
        return const [
          _ModuleEntry('شروع کار', 'ورود به بخش و مشاهده راهنما', Icons.play_arrow_rounded),
          _ModuleEntry('فهرست اطلاعات', 'مرور محتوای دسته‌بندی‌شده', Icons.list_alt_rounded),
          _ModuleEntry('راهنمای استفاده', 'توضیحات و نکات کاربردی', Icons.help_outline_rounded),
        ];
    }
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(title: Text(feature.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF17253E), Color(0xFF0E172B)]),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: champagne.withValues(alpha: .38)),
            ),
            child: Row(children: [
              Container(width: 48, height: 48, decoration: BoxDecoration(color: champagne.withValues(alpha: .14), borderRadius: BorderRadius.circular(14)), child: Icon(feature.icon, color: champagne, size: 27)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(feature.title, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
                const SizedBox(height: 5),
                Text(feature.subtitle, style: const TextStyle(color: Color(0xFFC0CADD), fontSize: 10, height: 1.6)),
              ])),
            ]),
          ),
          const SizedBox(height: 17),
          const _SectionHeading(title: 'بخش‌های این ماژول', action: 'دسترسی داخلی'),
          const SizedBox(height: 10),
          for (final entry in entries)
            _ModuleEntryTile(
              entry: entry,
              onTap: () => Navigator.of(context).push(_softPageRoute(
                builder: (_) => _ModuleSectionScreen(feature: feature, entry: entry),
              )),
            ),
          const SizedBox(height: 12),
          const _NoticeCard(
            title: 'آماده دریافت بانک اطلاعات',
            detail: 'ساختار صفحات و مسیرهای داخلی آماده‌سازی شده است. اطلاعات فنی پس از دریافت و بررسی مستندات وارد می‌شوند؛ در این نسخه محتوای تعمیراتی ساختگی نمایش داده نمی‌شود.',
            icon: Icons.storage_rounded,
          ),
          const SizedBox(height: 12),
          const _SafetyNote(),
        ],
      ),
    ),
  );
}

class _ModuleEntryTile extends StatelessWidget {
  final _ModuleEntry entry;
  final VoidCallback onTap;
  const _ModuleEntryTile({required this.entry, required this.onTap});

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 9),
    decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(16), border: Border.all(color: line)),
    child: Material(color: Colors.transparent, child: ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      leading: Container(width: 42, height: 42, decoration: BoxDecoration(color: champagne.withValues(alpha: .12), borderRadius: BorderRadius.circular(13)), child: Icon(entry.icon, color: champagne, size: 22)),
      title: Text(entry.title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
      subtitle: Padding(padding: const EdgeInsets.only(top: 4), child: Text(entry.subtitle, style: TextStyle(color: softText, fontSize: 10))),
      trailing: Icon(Icons.chevron_left_rounded, color: softText),
    )),
  );
}

class _ModuleSectionScreen extends StatefulWidget {
  final Feature feature;
  final _ModuleEntry entry;
  const _ModuleSectionScreen({required this.feature, required this.entry});

  @override
  State<_ModuleSectionScreen> createState() => _ModuleSectionScreenState();
}

class _ModuleSectionScreenState extends State<_ModuleSectionScreen> {
  final TextEditingController _search = TextEditingController();
  bool get _isBrandPage => widget.entry.title == 'بانک برندها' || widget.entry.title == 'انتخاب برند';
  bool get _isEmptyCatalog => widget.entry.title.contains('مدل') || widget.entry.title.contains('کد') || widget.entry.title.contains('بردها');
  bool get _isGuidePage => widget.entry.title == 'راهنمای تعمیر' || widget.entry.title == 'آموزش تعمیرات';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brandQuery = PackageYarData.normalizeSearchText(_search.text);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: Text(widget.entry.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
          children: [
            Text(widget.entry.subtitle, style: TextStyle(color: softText, fontSize: 11)),
            const SizedBox(height: 14),
            if (_isBrandPage || _isGuidePage) ...[
              TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: _isBrandPage ? 'جستجوی نام برند...' : 'جستجو در عنوان، برند، مدل یا متن راهنما...',
                  prefixIcon: Icon(Icons.search_rounded, color: champagne),
                  suffixIcon: IconButton(onPressed: () { _search.clear(); setState(() {}); }, icon: Icon(Icons.close_rounded, color: softText)),
                ),
              ),
              const SizedBox(height: 13),
            ],
            if (_isBrandPage) ...[
              FutureBuilder<List<Map<String, dynamic>>>(
                future: PackageYarData.brandEntries(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 36),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  if (snapshot.hasError) {
                    return _NoticeCard(
                      title: 'خطا در بارگذاری برندها',
                      detail: 'فایل بانک برندها خوانده نشد: ${snapshot.error}',
                      icon: Icons.error_outline,
                    );
                  }
                  final brands = snapshot.data ?? const <Map<String, dynamic>>[];
                  final visibleBrands = brands.where((entry) {
                    final name = PackageYarData.normalizeSearchText(entry['name']);
                    return brandQuery.isEmpty || name.contains(brandQuery);
                  }).toList();
                  return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    _SectionHeading(title: 'برندهای قابل انتخاب', action: '${visibleBrands.length} از ${brands.length} برند'),
                    const SizedBox(height: 10),
                    if (visibleBrands.isEmpty)
                      const _NoticeCard(title: 'برندی پیدا نشد', detail: 'عبارت جستجو را تغییر دهید.', icon: Icons.search_off_rounded)
                    else
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: visibleBrands.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 11,
                          crossAxisSpacing: 11,
                          childAspectRatio: 1.18,
                        ),
                        itemBuilder: (context, index) {
                          final entry = visibleBrands[index];
                          final brand = (entry['name'] ?? '').toString();
                          return _BrandLogoCard(
                            brand: brand,
                            logoKey: entry['logo_key']?.toString(),
                            onTap: () => Navigator.of(context).push(_softPageRoute(
                              builder: (_) => _BrandModelsScreen(brand: brand),
                            )),
                          );
                        },
                      ),
                  ]);
                },
              ),
            ] else if (_isGuidePage) ...[
              FutureBuilder<List<Map<String, dynamic>>>(
                future: PackageYarData.guideEntries(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) return const Padding(padding: EdgeInsets.all(28), child: Center(child: CircularProgressIndicator()));
                  if (snapshot.hasError) return _NoticeCard(title: 'خطا در بارگذاری راهنماها', detail: '${snapshot.error}', icon: Icons.error_outline);
                  final all = snapshot.data ?? const <Map<String, dynamic>>[];
                  final visible = all.where((g) => brandQuery.isEmpty || PackageYarData.matchesGuide(g, brandQuery)).toList();
                  return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    _SectionHeading(title: 'راهنماهای تعمیر آفلاین', action: '${visible.length} از ${all.length} راهنما'),
                    const SizedBox(height: 10),
                    if (visible.isEmpty) const _NoticeCard(title: 'راهنمایی پیدا نشد', detail: 'عبارت جستجو را تغییر دهید.', icon: Icons.search_off_rounded),
                    for (final guide in visible) _RepairGuideCard(guide: guide, onTap: () => Navigator.of(context).push(_softPageRoute(builder: (_) => RepairGuideDetailScreen(guide: guide)))),
                  ]);
                },
              ),
            ] else ...[
              const SizedBox(height: 8),
              _NoticeCard(
                title: _isEmptyCatalog ? 'اطلاعات این فهرست هنوز بارگذاری نشده' : 'قالب این بخش آماده است',
                detail: 'پس از دریافت فایل‌ها و مستندات شما، موارد این صفحه با جستجو، فیلتر و صفحه جزئیات اختصاصی نمایش داده می‌شوند. تا آن زمان نتیجه یا مقدار فنی حدس‌زده‌شده ارائه نمی‌شود.',
                icon: Icons.inventory_2_outlined,
              ),
            ],
            const SizedBox(height: 15),
            const _SafetyNote(),
          ],
        ),
      ),
    );
  }
}

String? _brandLogoAsset(String? logoKey) {
  if (logoKey == null || logoKey.trim().isEmpty) return null;
  // Logo files use the exact logo_key declared in the offline brand catalogue.
  return 'assets/brands/${logoKey.trim()}.png';
}

class _RepairGuideCard extends StatelessWidget {
  final Map<String, dynamic> guide;
  final VoidCallback onTap;
  const _RepairGuideCard({required this.guide, required this.onTap});

  String get _statusLabel {
    switch ((guide['status'] ?? '').toString()) {
      case 'verified': return 'تأییدشده';
      case 'needs_review': return 'نیازمند بررسی';
      case 'source_extracted': return 'استخراج‌شده از منبع';
      default: return 'وضعیت نامشخص';
    }
  }

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(15), border: Border.all(color: line)),
    child: Material(color: Colors.transparent, child: ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      leading: Icon(Icons.menu_book_rounded, color: champagne, size: 27),
      title: Text((guide['title'] ?? 'راهنمای تعمیر').toString(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
      subtitle: Padding(padding: const EdgeInsets.only(top: 5), child: Text('${guide['category'] ?? guide['brand'] ?? 'عمومی'} • $_statusLabel', style: TextStyle(color: softText, fontSize: 10))),
      trailing: Icon(Icons.chevron_left_rounded, color: softText),
    )),
  );
}

class RepairGuideDetailScreen extends StatelessWidget {
  final Map<String, dynamic> guide;
  const RepairGuideDetailScreen({super.key, required this.guide});

  @override
  Widget build(BuildContext context) {
    final steps = (guide['diagnostic_steps'] as List? ?? const []).map((e) => e.toString()).toList();
    final models = (guide['models'] as List? ?? const []).map((e) => e.toString()).toList();
    final symptoms = (guide['symptoms'] as List? ?? const []).map((e) => e.toString()).toList();
    final status = (guide['status'] ?? '').toString();
    final statusLabel = status == 'verified' ? 'تأییدشده' : status == 'needs_review' ? 'نیازمند بررسی' : status == 'source_extracted' ? 'استخراج‌شده از منبع' : 'وضعیت نامشخص';
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: Text((guide['title'] ?? 'جزئیات راهنما').toString(), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold))),
        body: ListView(padding: const EdgeInsets.all(18), children: [
          _NoticeCard(title: '${guide['category'] ?? guide['brand'] ?? 'راهنمای عمومی'} • $statusLabel', detail: (guide['summary'] ?? '').toString(), icon: Icons.info_outline_rounded),
          if (models.isNotEmpty) ...[const SizedBox(height: 12), _NoticeCard(title: 'مدل‌های ذکرشده', detail: models.join('، '), icon: Icons.devices_rounded)],
          if (symptoms.isNotEmpty) ...[const SizedBox(height: 14), const Text('نشانه‌ها', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)), const SizedBox(height: 6), for (final symptom in symptoms) Padding(padding: const EdgeInsets.only(bottom: 5), child: Text('• $symptom', style: TextStyle(color: softText, height: 1.7, fontSize: 11)))],
          if (steps.isNotEmpty) ...[const SizedBox(height: 16), const Text('مراحل عیب‌یابی', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)), const SizedBox(height: 8), for (var i=0; i<steps.length; i++) Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(12), border: Border.all(color: line)), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${i+1}.', style: TextStyle(color: champagne, fontWeight: FontWeight.bold)), const SizedBox(width: 8), Expanded(child: Text(steps[i], style: const TextStyle(fontSize: 11, height: 1.7)))]))],
          if ((guide['repair_guidance'] ?? '').toString().isNotEmpty) ...[const SizedBox(height: 14), const Text('راهنمای تعمیر', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)), const SizedBox(height: 6), Text(guide['repair_guidance'].toString(), style: TextStyle(color: softText, height: 1.8, fontSize: 11))],
          if ((guide['safety'] ?? '').toString().isNotEmpty) ...[const SizedBox(height: 14), _NoticeCard(title: 'هشدار ایمنی', detail: guide['safety'].toString(), icon: Icons.health_and_safety_rounded)],
          if ((guide['source'] ?? '').toString().isNotEmpty) ...[const SizedBox(height: 12), _NoticeCard(title: 'منبع', detail: '${guide['source']}${(guide['source_url'] ?? '').toString().isNotEmpty ? '\n${guide['source_url']}' : ''}', icon: Icons.source_outlined)],
          const SizedBox(height: 12), const _SafetyNote(),
        ]),
      ),
    );
  }
}

class _BrandLogoCard extends StatelessWidget {
  final String brand;
  final String? logoKey;
  final VoidCallback onTap;
  const _BrandLogoCard({required this.brand, required this.logoKey, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final asset = _brandLogoAsset(logoKey);
    return Material(
      color: panel,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: champagne.withValues(alpha: .30)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: Center(
                  child: Container(
                    width: double.infinity,
                    height: 88,
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7F8FA),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: asset == null
                        ? Center(
                            child: Text(
                              brand.split(' ').first.toUpperCase(),
                              maxLines: 2,
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF243650),
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                                letterSpacing: .3,
                              ),
                            ),
                          )
                        : Image.asset(
                            asset,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => Center(
                              child: Text(
                                brand.split(' ').first.toUpperCase(),
                                maxLines: 2,
                                textAlign: TextAlign.center,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFF243650),
                                  fontSize: 17,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                brand,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text('مشاهده مدل‌ها', style: TextStyle(color: softText, fontSize: 9)),
            ],
          ),
        ),
      ),
    );
  }
}

class _BrandModelsScreen extends StatelessWidget {
  final String brand;
  const _BrandModelsScreen({required this.brand});

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      backgroundColor: ink,
      appBar: AppBar(backgroundColor: ink, foregroundColor: _lightPalette ? const Color(0xFF17253E) : Colors.white, title: Text(brand, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: PackageYarData.sourceModelsForBrand(brand),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) return Center(child: CircularProgressIndicator(color: champagne));
          if (snapshot.hasError) return Center(child: Padding(padding: const EdgeInsets.all(20), child: Text('بارگذاری مدل‌ها ناموفق بود. دوباره تلاش کنید.', style: TextStyle(color: softText))));
          final models = snapshot.data ?? const <Map<String, dynamic>>[];
          return ListView(padding: const EdgeInsets.all(18), children: [
            Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(17), border: Border.all(color: line)), child: Row(children: [
              Icon(Icons.devices_other_rounded, color: champagne, size: 28), const SizedBox(width: 11),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('مدل‌های ثبت‌شده برای این برند', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                const SizedBox(height: 5), Text('${models.length} مدل از فهرست اصلی برندها؛ تعداد کدهای موجود برای هر مدل جداگانه نمایش داده می‌شود.', style: TextStyle(color: softText, fontSize: 10)),
              ])),
            ])),
            const SizedBox(height: 15),
            if (models.isEmpty) const _NoticeCard(title: 'مدلی برای این برند ثبت نشده', detail: 'در فهرست فعلی برندها، مدلی برای این برند ثبت نشده است.', icon: Icons.info_outline),
            for (final model in models) Container(
              margin: const EdgeInsets.only(bottom: 8), decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(13), border: Border.all(color: line)),
              child: Material(color: Colors.transparent, child: ListTile(
                dense: true, leading: Icon(Icons.memory_rounded, color: champagne),
                title: Text(model['name'].toString(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                subtitle: Text('${model['record_count']} کد خطای منطبق • ورود به پرونده فنی مدل', style: TextStyle(color: softText, fontSize: 9)),
                trailing: Icon(Icons.chevron_left_rounded, color: champagne),
                onTap: () => Navigator.of(context).push(_softPageRoute(builder: (_) => _ModelHubScreen(brand: brand, model: model['filter_key'].toString(), modelTitle: model['name'].toString()))),
              )),
            ),
            const SizedBox(height: 8),
            FutureBuilder<Map<String, dynamic>?>(
              future: PackageYarData.boardSectionForBrand(brand),
              builder: (context, boardSnapshot) {
                final row = boardSnapshot.data;
                if (row == null) return const SizedBox.shrink();
                return Container(
                  decoration: BoxDecoration(color: panel2, borderRadius: BorderRadius.circular(14), border: Border.all(color: line)),
                  child: ListTile(
                    leading: Icon(Icons.menu_book_rounded, color: champagne),
                    title: const Text('karland.ir', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    subtitle: Text('مرجع رسمی گروه کارلند', style: TextStyle(color: softText, fontSize: 9)),
                    trailing: Icon(Icons.chevron_left_rounded, color: champagne),
                    onTap: () => Navigator.of(context).push(_softPageRoute(builder: (_) => _BoardBrandReferenceScreen(brand: brand, section: row))),
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
            FutureBuilder<List<Map<String, dynamic>>>(
              future: PackageYarData.boardRepairArticles(brand),
              builder: (context, articleSnapshot) {
                final articles = articleSnapshot.data ?? const <Map<String, dynamic>>[];
                if (articles.isEmpty) return const SizedBox.shrink();
                return Container(
                  margin: const EdgeInsets.only(top: 8),
                  decoration: BoxDecoration(color: panel2, borderRadius: BorderRadius.circular(14), border: Border.all(color: line)),
                  child: ListTile(
                    leading: Icon(Icons.handyman_rounded, color: champagne),
                    title: const Text('عیوب شایع و روش‌های تعمیر در برد پکیج', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    subtitle: Text('${articles.length} مطلب استخراج‌شده از منبع', style: TextStyle(color: softText, fontSize: 9)),
                    trailing: Icon(Icons.chevron_left_rounded, color: champagne),
                    onTap: () => Navigator.of(context).push(_softPageRoute(builder: (_) => _BoardArticleListScreen(brand: brand, articles: articles))),
                  ),
                );
              },
            ),
            const SizedBox(height: 10), const _SafetyNote(),
          ]);
        },
      ),
    ),
  );
}

class _ModelHubScreen extends StatelessWidget {
  final String brand;
  final String model;
  final String modelTitle;
  const _ModelHubScreen({required this.brand, required this.model, required this.modelTitle});

  @override
  Widget build(BuildContext context) {
    final entries = <_ModuleEntry>[
      const _ModuleEntry('کدهای خطا', 'کدهای ثبت‌شده برای همین مدل', Icons.error_outline_rounded),
      const _ModuleEntry('عیب‌یابی و روش تعمیر', 'راهنماهای منطبق با مدل انتخابی', Icons.troubleshoot_rounded),
      const _ModuleEntry('قطعات و جانمایی', 'شناخت قطعات ثبت‌شده برای مدل', Icons.precision_manufacturing_outlined),
      const _ModuleEntry('تعمیر برد الکترونیکی', 'مطالب مرتبط با برد همین مدل', Icons.memory_rounded),
      const _ModuleEntry('آموزش و دفترچه راهنما', 'آموزش‌ها و مستندات موجود', Icons.menu_book_rounded),
    ];
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: ink,
        appBar: AppBar(
          backgroundColor: ink,
          foregroundColor: _lightPalette ? const Color(0xFF17253E) : Colors.white,
          title: Text('$brand • $modelTitle', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        ),
        body: ListView(
          padding: const EdgeInsets.all(17),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF17253E), Color(0xFF0E172B)]),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: champagne.withValues(alpha: .38)),
              ),
              child: Row(children: [
                Icon(Icons.devices_other_rounded, color: champagne, size: 30),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('پرونده فنی مدل', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 5),
                  Text('اطلاعات هر بخش فقط در صورت وجود رکورد منطبق با این مدل نمایش داده می‌شود.', style: TextStyle(color: const Color(0xFFC0CADD), fontSize: 10, height: 1.6)),
                ])),
              ]),
            ),
            const SizedBox(height: 16),
            for (final entry in entries)
              _ModuleEntryTile(
                entry: entry,
                onTap: () => Navigator.of(context).push(_softPageRoute(
                  builder: (_) => _ModelContentScreen(brand: brand, model: model, modelTitle: modelTitle, section: entry.title),
                )),
              ),
            const SizedBox(height: 8),
            const _SafetyNote(),
          ],
        ),
      ),
    );
  }
}

class _ModelContentScreen extends StatelessWidget {
  final String brand;
  final String model;
  final String modelTitle;
  final String section;
  const _ModelContentScreen({required this.brand, required this.model, required this.modelTitle, required this.section});

  String _normalize(Object? value) => PackageYarData.normalizeSearchText(value);

  bool _matchesSection(Map<String, dynamic> guide) {
    final text = _normalize('${guide['title'] ?? ''} ${guide['category'] ?? ''}');
    switch (section) {
      case 'قطعات و جانمایی':
        return ['قطعه', 'پمپ', 'مبدل', 'شیر', 'فن', 'فلومتر', 'ntc', 'سنسور', 'مدار'].any((word) => text.contains(word));
      case 'تعمیر برد الکترونیکی':
        return ['برد', 'الکترونیک', 'مدار فرمان', 'شماتیک', 'رله', 'ترایاک'].any((word) => text.contains(word));
      case 'آموزش و دفترچه راهنما':
        return ['آموزش', 'دفترچه', 'راهنما', 'سرویس', 'شناخت'].any((word) => text.contains(word));
      case 'عیب‌یابی و روش تعمیر':
        return ['عیب', 'تعمیر', 'خطا', 'رفع', 'خرابی'].any((word) => text.contains(word));
      default:
        return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isErrors = section == 'کدهای خطا';
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: ink,
        appBar: AppBar(backgroundColor: ink, title: Text('$section • $modelTitle', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold))),
        body: isErrors
            ? FutureBuilder<List<Map<String, dynamic>>>(
                future: PackageYarData.sourceErrorsForModel(brand, model),
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) return Center(child: CircularProgressIndicator(color: champagne));
                  if (snapshot.hasError) return Center(child: Text('بارگذاری کدها ناموفق بود.', style: TextStyle(color: softText)));
                  final rows = snapshot.data ?? const <Map<String, dynamic>>[];
                  return ListView(padding: const EdgeInsets.all(16), children: [
                    _SectionHeading(title: 'کدهای خطای $modelTitle', action: '${rows.length} رکورد'),
                    const SizedBox(height: 10),
                    if (rows.isEmpty) const _NoticeCard(title: 'کدی برای این مدل ثبت نشده', detail: 'در بانک فعلی رکورد مستقلی برای این مدل وجود ندارد؛ کدهای مدل‌های دیگر نمایش داده نمی‌شوند.', icon: Icons.info_outline),
                    for (final row in rows) _ErrorRecordCard(item: row),
                    const _SafetyNote(),
                  ]);
                },
              )
            : FutureBuilder<List<Map<String, dynamic>>>(
                future: PackageYarData.guideEntries(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) return Center(child: CircularProgressIndicator(color: champagne));
                  if (snapshot.hasError) return Center(child: Text('بارگذاری اطلاعات ناموفق بود.', style: TextStyle(color: softText)));
                  final brandKey = _normalize(brand);
                  final modelKey = _normalize(modelTitle);
                  final rows = (snapshot.data ?? const <Map<String, dynamic>>[]).where((guide) {
                    if (_normalize(guide['brand']) != brandKey) return false;
                    final models = (guide['models'] as List? ?? const []).map(_normalize).toList();
                    if (!models.contains(modelKey)) return false;
                    return _matchesSection(guide);
                  }).toList();
                  return ListView(padding: const EdgeInsets.all(16), children: [
                    _SectionHeading(title: '$section برای $modelTitle', action: '${rows.length} مطلب منطبق'),
                    const SizedBox(height: 10),
                    if (rows.isEmpty) const _NoticeCard(title: 'محتوای منطبق موجود نیست', detail: 'در بانک فعلی مطلبی با تطبیق هم‌زمان برند، مدل و این بخش ثبت نشده است. اطلاعات عمومی یا مدل دیگر به‌جای آن نمایش داده نمی‌شود.', icon: Icons.info_outline),
                    for (final guide in rows) _RepairGuideCard(guide: guide, onTap: () => Navigator.of(context).push(_softPageRoute(builder: (_) => RepairGuideDetailScreen(guide: guide)))),
                    const _SafetyNote(),
                  ]);
                },
              ),
      ),
    );
  }
}

class _BoardArticleListScreen extends StatelessWidget {
  final String brand;
  final List<Map<String, dynamic>> articles;
  const _BoardArticleListScreen({required this.brand, required this.articles});
  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      backgroundColor: ink,
      appBar: AppBar(backgroundColor: ink, title: Text('عیوب شایع • $brand', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const _NoticeCard(title: 'karland.ir • مرجع رسمی گروه کارلند', detail: 'مرجع رسمی گروه کارلند؛ اطلاعات فنی باید با مدل و نسخه دقیق برد تطبیق داده شوند.', icon: Icons.info_outline),
        const SizedBox(height: 10),
        for (final article in articles) Container(
          margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(15), border: Border.all(color: line)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text((article['title'] ?? '').toString(), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            SelectableText((article['description'] ?? '').toString(), style: const TextStyle(fontSize: 11, height: 1.85)),
            const SizedBox(height: 6),
            Text('منبع: karland.ir', style: TextStyle(color: softText, fontSize: 9)),
          ]),
        ),
        const _SafetyNote(),
      ]),
    ),
  );
}

class _ModelErrorsScreen extends StatelessWidget {
  final String brand, model;
  const _ModelErrorsScreen({required this.brand, required this.model});
  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      backgroundColor: ink,
      appBar: AppBar(backgroundColor: ink, title: Text(model == '__unassigned__' ? '$brand • کدهای عمومی برند' : '$brand • $model', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold))),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: PackageYarData.sourceErrorsForModel(brand, model),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) return Center(child: CircularProgressIndicator(color: champagne));
          if (snapshot.hasError) return Center(child: Padding(padding: const EdgeInsets.all(20), child: Text('بارگذاری کدها ناموفق بود. دوباره تلاش کنید.', style: TextStyle(color: softText))));
          final rows = snapshot.data ?? const <Map<String, dynamic>>[];
          return ListView(padding: const EdgeInsets.all(16), children: [
            _SectionHeading(title: model == '__unassigned__' ? 'کدهای عمومی برند؛ مدل در منبع مشخص نشده' : 'کدهای خطای $model', action: '${rows.length} رکورد مستقل'),
            const SizedBox(height: 10),
            if (rows.isEmpty) const _NoticeCard(title: 'کدی برای این مدل ثبت نشده', detail: 'در فایل عیب‌یابی پکیج رکوردی برای این مدل استخراج نشد؛ از تعمیم کدهای مدل دیگر خودداری کنید.', icon: Icons.info_outline),
            for (final row in rows) _ErrorRecordCard(item: row),
            const _SafetyNote(),
          ]);
        },
      ),
    ),
  );
}

class _BoardBrandReferenceScreen extends StatelessWidget {
  final String brand;
  final Map<String, dynamic> section;
  const _BoardBrandReferenceScreen({required this.brand, required this.section});
  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      backgroundColor: ink,
      appBar: AppBar(backgroundColor: ink, title: Text('مرجع برد پکیج • $brand', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold))),
      body: ListView(padding: const EdgeInsets.all(17), children: [
        const _NoticeCard(title: 'متن استخراج‌شده از APK برد پکیج', detail: 'این بخش متن منبع را حفظ می‌کند. کدهای این متن تا زمانی که مدل دقیق و مرز هر رکورد روشن نباشد، به مدل دیگری نسبت داده نمی‌شوند.', icon: Icons.info_outline),
        const SizedBox(height: 10),
        if ((section['error_records'] as List? ?? const []).isNotEmpty) ...[
          _SectionHeading(title: 'کدهای مستقل استخراج‌شده از برد پکیج', action: '${(section['error_records'] as List).length} کد'),
          const SizedBox(height: 8),
          for (final value in (section['error_records'] as List).whereType<Map>()) _ErrorRecordCard(item: Map<String, dynamic>.from(value)),
          const SizedBox(height: 8),
        ],
        Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(16), border: Border.all(color: line)),
          child: SelectableText((section['description'] ?? '').toString(), style: const TextStyle(fontSize: 12, height: 1.9))),
        const SizedBox(height: 10), const _SafetyNote(),
      ]),
    ),
  );
}

class _NoticeCard extends StatelessWidget {
  final String title, detail;
  final IconData icon;
  const _NoticeCard({required this.title, required this.detail, required this.icon});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(16), border: Border.all(color: line)),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: champagne, size: 23),
      const SizedBox(width: 11),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Text(detail, style: TextStyle(color: softText, fontSize: 11, height: 1.7)),
      ])),
    ]),
  );
}

class _SafetyNote extends StatelessWidget {
  const _SafetyNote();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(color: const Color(0xFF30271B), borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFF6D5730))),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(Icons.shield_outlined, color: champagne, size: 21),
      SizedBox(width: 9),
      Expanded(child: Text('راهنماهای ایمنی هرگز شامل حذف یا دور زدن حفاظت‌های گاز، شعله، دود و دما نخواهند بود.', style: TextStyle(color: Color(0xFFE8D8B4), fontSize: 10, height: 1.7))),
    ]),
  );
}


class VoiceAssistantScreen extends StatefulWidget {
  const VoiceAssistantScreen({super.key});
  @override
  State<VoiceAssistantScreen> createState() => _VoiceAssistantScreenState();
}

class _VoiceAssistantScreenState extends State<VoiceAssistantScreen> {
  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _tts = FlutterTts();
  final TextEditingController _text = TextEditingController();
  String _language = 'fa-IR';
  String _status = 'برای شروع، زبان را انتخاب و میکروفون را لمس کنید.';
  bool _available = false;
  bool _listening = false;
  bool _speaking = false;
  double _speed = .48;

  @override
  void initState() {
    super.initState();
    _initializeSpeech();
    _tts.setCompletionHandler(() { if (mounted) setState(() => _speaking = false); });
    _tts.setCancelHandler(() { if (mounted) setState(() => _speaking = false); });
    _tts.setErrorHandler((message) {
      if (!mounted) return;
      setState(() { _speaking = false; _status = 'خطای پخش صدا: $message'; });
    });
  }

  Future<void> _initializeSpeech() async {
    try {
      final available = await _speech.initialize(
        onStatus: (status) {
          if (!mounted) return;
          setState(() {
            _listening = status == 'listening';
            if (status == 'done' || status == 'notListening') {
              _status = _text.text.trim().isEmpty
                  ? 'گفتاری دریافت نشد؛ مجوز میکروفون و سرویس گفتار گوشی را بررسی کنید.'
                  : 'گفتار دریافت شد؛ متن را بررسی کنید.';
            }
          });
        },
        onError: (error) {
          if (!mounted) return;
          setState(() {
            _listening = false;
            _status = 'خطای میکروفون یا تشخیص گفتار: ${error.errorMsg}';
          });
        },
      );
      if (!mounted) return;
      setState(() {
        _available = available;
        _status = available
            ? 'میکروفون آماده است. زبان گفتار را انتخاب کنید.'
            : 'سرویس تشخیص گفتار در دسترس نیست؛ مجوز میکروفون، اتصال اینترنت و سرویس گفتار گوشی را بررسی کنید.';
      });
    } catch (error) {
      if (mounted) setState(() {
        _available = false;
        _listening = false;
        _status = 'راه‌اندازی میکروفون ناموفق بود: $error';
      });
    }
  }

  Future<void> _startListening() async {
    if (_listening) {
      await _speech.stop();
      if (mounted) setState(() {
        _listening = false;
        _status = _text.text.trim().isEmpty ? 'صدایی دریافت نشد؛ دوباره تلاش کنید.' : 'گفتار دریافت شد؛ متن را بررسی کنید.';
      });
      return;
    }
    if (!_available) {
      await _initializeSpeech();
      if (!_available) return;
    }
    try {
      await _tts.stop();
      if (mounted) setState(() { _speaking = false; _text.clear(); _status = 'در حال گوش‌دادن... اکنون صحبت کنید.'; });
      await _speech.listen(
        localeId: _language,
        listenFor: const Duration(seconds: 45),
        pauseFor: const Duration(seconds: 5),
        onResult: (result) {
          if (!mounted) return;
          setState(() {
            _text.value = TextEditingValue(
              text: result.recognizedWords,
              selection: TextSelection.collapsed(offset: result.recognizedWords.length),
            );
            if (result.finalResult) _status = 'گفتار دریافت شد؛ متن را بررسی کنید.';
          });
        },
      );
      if (mounted && !_speech.isListening) {
        setState(() => _status = 'ضبط شروع نشد؛ مجوز میکروفون و سرویس تشخیص گفتار را بررسی کنید.');
      }
    } catch (error) {
      if (mounted) setState(() {
        _listening = false;
        _status = 'شروع دریافت صدا ناموفق بود: $error';
      });
    }
  }

  Future<void> _speakText() async {
    final value = _text.text.trim();
    if (value.isEmpty) {
      if (mounted) setState(() => _status = 'ابتدا متن را وارد کنید یا با میکروفون صحبت کنید.');
      return;
    }
    try {
      await _speech.stop();
      await _tts.stop();
      final supported = await _tts.isLanguageAvailable(_language);
      if (supported != true) {
        if (mounted) setState(() {
          _speaking = false;
          _status = _language == 'fa-IR'
              ? 'صدای فارسی روی گوشی نصب یا پشتیبانی نمی‌شود؛ بسته صدای فارسی را در تنظیمات تبدیل متن به گفتار نصب کنید.'
              : 'صدای انگلیسی روی گوشی نصب یا پشتیبانی نمی‌شود؛ موتور تبدیل متن به گفتار را بررسی کنید.';
        });
        return;
      }
      await _tts.setLanguage(_language);
      await _tts.setSpeechRate(_speed);
      await _tts.setVolume(1.0);
      if (mounted) setState(() { _listening = false; _speaking = true; _status = 'در حال خواندن متن...'; });
      final result = await _tts.speak(value);
      if (result == 0 && mounted) setState(() {
        _speaking = false;
        _status = 'پخش صدا شروع نشد؛ موتور گفتار گوشی را بررسی کنید.';
      });
    } catch (error) {
      if (mounted) setState(() {
        _speaking = false;
        _status = 'خواندن متن ناموفق بود: $error';
      });
    }
  }

  Future<void> _changeLanguage(String value) async {
    await _speech.stop();
    await _tts.stop();
    setState(() {
      _language = value;
      _listening = false;
      _speaking = false;
      _status = value == 'fa-IR' ? 'زبان فارسی انتخاب شد.' : 'English language selected.';
    });
  }

  @override
  void dispose() {
    _speech.stop();
    _tts.stop();
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(
        title: const Text('دستیار صوتی پکیج‌یار', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF17253E), Color(0xFF0E172B)]),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: champagne.withValues(alpha: .42)),
              boxShadow: [BoxShadow(color: champagne.withValues(alpha: .10), blurRadius: 18)],
            ),
            child: Column(children: [
              Row(children: [
                Icon(Icons.record_voice_over_rounded, color: champagne, size: 25),
                const SizedBox(width: 9),
                const Expanded(child: Text('گفت‌وگوی صوتی دو‌زبانه', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800))),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                  decoration: BoxDecoration(color: champagne.withValues(alpha: .13), borderRadius: BorderRadius.circular(8)),
                  child: Text('FA / EN', style: TextStyle(color: champagne, fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              ]),
              const SizedBox(height: 18),
              DropdownButtonFormField<String>(
                value: _language,
                dropdownColor: const Color(0xFF17253E),
                style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
                iconEnabledColor: const Color(0xFFE8B943),
                decoration: InputDecoration(
                  labelText: 'زبان گفتار و پاسخ صوتی',
                  labelStyle: const TextStyle(color: Color(0xFFE8EDF6), fontSize: 12, fontWeight: FontWeight.w600),
                  floatingLabelStyle: const TextStyle(color: Color(0xFFE3C77A), fontSize: 12, fontWeight: FontWeight.w700),
                  filled: true,
                  fillColor: const Color(0xFF10264A),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: Colors.white.withValues(alpha: .28)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFE3C77A), width: 1.3),
                  ),
                ),
                items: const [
                  DropdownMenuItem(value: 'fa-IR', child: Text('فارسی', style: TextStyle(color: Colors.white))),
                  DropdownMenuItem(value: 'en-US', child: Text('English', style: TextStyle(color: Colors.white))),
                ],
                onChanged: (value) { if (value != null) _changeLanguage(value); },
              ),
              const SizedBox(height: 20),
              InkWell(
                onTap: _listening ? () => _speech.stop() : _startListening,
                borderRadius: BorderRadius.circular(60),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 94, height: 94,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _listening ? const Color(0xFFB94C4C) : champagne,
                    boxShadow: [BoxShadow(color: (_listening ? const Color(0xFFB94C4C) : champagne).withValues(alpha: .28), blurRadius: 22, spreadRadius: 3)],
                  ),
                  child: Icon(_listening ? Icons.stop_rounded : Icons.mic_rounded, color: const Color(0xFF17253E), size: 42),
                ),
              ),
              const SizedBox(height: 12),
              Text(_listening ? 'برای پایان لمس کنید' : 'برای صحبت لمس کنید', style: TextStyle(color: champagne, fontWeight: FontWeight.bold, fontSize: 12)),
              const SizedBox(height: 8),
              Text(_status, textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFFC0CADD), fontSize: 11, height: 1.7)),
            ]),
          ),
          const SizedBox(height: 16),
          Text('متن تشخیص‌داده‌شده', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextField(
            controller: _text,
            minLines: 3,
            maxLines: 6,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(hintText: 'متن گفتار اینجا نمایش داده می‌شود؛ می‌توانید آن را ویرایش کنید.'),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: _text.text.trim().isEmpty ? null : _speakText,
                icon: Icon(_speaking ? Icons.volume_up_rounded : Icons.play_arrow_rounded),
                label: const Text('خواندن متن'),
                style: FilledButton.styleFrom(backgroundColor: champagne, foregroundColor: const Color(0xFF17253E)),
              ),
            ),
            const SizedBox(width: 9),
            IconButton.filledTonal(
              onPressed: () async { await _tts.stop(); if (mounted) setState(() { _speaking = false; _status = 'پخش متوقف شد.'; }); },
              icon: const Icon(Icons.stop_rounded),
              tooltip: 'توقف صدا',
            ),
          ]),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(15), border: Border.all(color: line)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('سرعت خواندن', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              Slider(
                value: _speed,
                min: .25,
                max: .75,
                divisions: 10,
                activeColor: champagne,
                label: _speed.toStringAsFixed(2),
                onChanged: (value) => setState(() => _speed = value),
              ),
            ]),
          ),
          const SizedBox(height: 14),
          const _NoticeCard(
            title: 'اتصال به پاسخ‌های فنی',
            detail: 'تبدیل گفتار به متن به سرویس تشخیص گفتار گوشی وابسته است و ممکن است برای فارسی به اینترنت یا نصب بسته زبان نیاز داشته باشد. خواندن متن نیز به نصب صدای فارسی یا انگلیسی در تنظیمات تبدیل متن به گفتار گوشی وابسته است. اگر سرویس یا زبان در دسترس نباشد، پیام خطای مشخص نمایش داده می‌شود.',
            icon: Icons.info_outline_rounded,
          ),
          const SizedBox(height: 12),
          const _SafetyNote(),
        ],
      ),
    ),
  );
}

class _ReadAloudButton extends StatefulWidget {
  final String text;
  const _ReadAloudButton({required this.text});
  @override
  State<_ReadAloudButton> createState() => _ReadAloudButtonState();
}

class _ReadAloudButtonState extends State<_ReadAloudButton> {
  final FlutterTts _tts = FlutterTts();
  bool _playing = false;

  @override
  void initState() {
    super.initState();
    _tts.setCompletionHandler(() { if (mounted) setState(() => _playing = false); });
    _tts.setErrorHandler((message) {
      if (!mounted) return;
      setState(() => _playing = false);
    });
  }

  @override
  void dispose() { _tts.stop(); super.dispose(); }

  Future<void> _toggle() async {
    if (_playing) {
      await _tts.stop();
      if (mounted) setState(() => _playing = false);
      return;
    }
    try {
      final value = widget.text.trim();
      if (value.isEmpty) return;
      final supported = await _tts.isLanguageAvailable('fa-IR');
      if (supported != true) {
        if (mounted) _message(context, 'خواندن صوتی', 'صدای فارسی روی گوشی نصب یا پشتیبانی نمی‌شود. بسته صدای فارسی را در تنظیمات تبدیل متن به گفتار نصب کنید.');
        return;
      }
      await _tts.stop();
      await _tts.setLanguage('fa-IR');
      await _tts.setSpeechRate(.48);
      await _tts.setVolume(1.0);
      if (mounted) setState(() => _playing = true);
      await _tts.speak(value);
    } catch (error) {
      if (mounted) {
        setState(() => _playing = false);
        _message(context, 'خواندن صوتی', 'پخش متن ناموفق بود: $error');
      }
    }
  }

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: _toggle,
    icon: Icon(_playing ? Icons.stop_circle_outlined : Icons.volume_up_rounded),
    label: Text(_playing ? 'توقف خواندن' : 'خواندن صوتی این صفحه'),
    style: OutlinedButton.styleFrom(
      foregroundColor: champagne,
      side: BorderSide(color: champagne.withValues(alpha: .5)),
      padding: const EdgeInsets.symmetric(vertical: 13),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
    ),
  );
}


void _message(BuildContext context, String title, String detail) {
  showDialog<void>(
    context: context,
    builder: (_) => AlertDialog(
      backgroundColor: panel,
      title: Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      content: Text(detail, style: TextStyle(color: softText, fontSize: 12, height: 1.7)),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text('باشه', style: TextStyle(color: champagne)))],
    ),
  );
}