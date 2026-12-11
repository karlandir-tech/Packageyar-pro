import 'dart:convert';
import 'package:flutter/services.dart';

/// Offline-first read-only database bundled with the application.
class PackageYarDatabase {
  PackageYarDatabase._({
    required this.brands,
    required this.errors,
    required this.guides,
  });

  final List<Map<String, dynamic>> brands;
  final List<Map<String, dynamic>> errors;
  final List<Map<String, dynamic>> guides;

  static Future<PackageYarDatabase>? _instance;

  static Future<PackageYarDatabase> load() {
    return _instance ??= _load();
  }

  static Future<PackageYarDatabase> _load() async {
    final values = await Future.wait([
      rootBundle.loadString('assets/database/brands_models.fa.json'),
      rootBundle.loadString('assets/database/error_codes.fa.json'),
      rootBundle.loadString('assets/database/repair_guides.fa.json'),
    ]);

    final brandJson = jsonDecode(values[0]) as Map<String, dynamic>;
    final errorJson = jsonDecode(values[1]) as Map<String, dynamic>;
    final guideJson = jsonDecode(values[2]) as Map<String, dynamic>;

    return PackageYarDatabase._(
      brands: _maps(brandJson['brands']),
      errors: _maps(errorJson['entries']),
      guides: _maps(guideJson['guides']),
    );
  }

  static List<Map<String, dynamic>> _maps(dynamic value) {
    if (value is! List) return const [];
    return value
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList(growable: false);
  }

  List<String> modelsForBrand(String brand) {
    final match = brands.where((item) => _sameBrand(item['name']?.toString() ?? '', brand) || _stringList(item['aliases']).any((alias) => _sameBrand(alias, brand)));
    if (match.isEmpty) return const [];
    final models = match.first['models'];
    if (models is! List) return const [];
    return models.map((value) => value.toString()).toList(growable: false);
  }

  List<Map<String, dynamic>> searchErrors({
    String query = '',
    String brand = 'همه',
  }) {
    final q = _normalize(query);
    return errors.where((entry) {
      // Do not surface records explicitly marked as conflicting/ambiguous.
      // They remain in the bundled database for editorial review, but must not
      // be presented as diagnostic answers to technicians.
      // Butane diagnostic rows are shown only after a model-specific official-source
      // verification. Third-party extracts remain stored for editorial review and
      // must not be presented as confirmed repair answers.
      if (entryBrandIsButane(entry) && entry['status'] != 'verified_from_official_source') return false;
      if (entry['status'] == 'needs_review') return false;
      final entryBrand = (entry['brand'] ?? '').toString();
      if (brand != 'همه' && !_sameBrand(entryBrand, brand)) return false;
      if (q.isEmpty) return true;
      final fields = <String>[
        entry['code']?.toString() ?? '',
        entryBrand,
        entry['family']?.toString() ?? '',
        entry['summary']?.toString() ?? '',
        entry['source_scope']?.toString() ?? '',
        ..._stringList(entry['models']),
        ..._stringList(entry['possible_causes']),
      ];
      return fields.any((field) => _normalize(field).contains(q));
    }).toList(growable: false);
  }

  List<Map<String, dynamic>> searchGuides({String query = '', String brand = 'همه'}) {
    final q = _normalize(query);
    return guides.where((guide) {
      final guideBrand = guide['brand']?.toString() ?? '';
      if (brand != 'همه' && !_sameBrand(guideBrand, brand)) return false;
      if (q.isEmpty) return true;
      final text = [guide['title'], guide['summary'], guide['category'], guide['repair_guidance'], ..._stringList(guide['symptoms'])]
          .map((value) => value?.toString() ?? '').join(' ');
      return _normalize(text).contains(q);
    }).toList(growable: false);
  }

  static bool entryBrandIsButane(Map<String, dynamic> entry) {
    final brand = (entry['brand'] ?? '').toString();
    return _sameBrand(brand, 'بوتان');
  }

  static String _brandKey(String value) {
    final normalized = value.trim().toLowerCase()
        .replaceAll('ي', 'ی').replaceAll('ك', 'ک')
        .replaceAll(RegExp(r'\s+'), ' ');
    final latin = normalized.replaceAll(RegExp(r'[^a-z0-9]'), '');
    const latinAliases = <String, String>{
      'butan': 'بوتان', 'iranradiator': 'ایران رادیاتور', 'lorch': 'لورچ',
      'isatis': 'ایساتیس', 'airfel': 'ایرفل', 'baymak': 'بایماک',
      'falke': 'فالکه', 'mercury': 'مرکوری', 'duotherm': 'دئوترم',
      'rayinternational': 'ری', 'fondital': 'فوندیتال', 'unical': 'یونیکال',
      'saunierduval': 'سونیه دوال', 'baykan': 'بایکان', 'bykanvista': 'ویستا',
      'zass': 'زاس', 'novaflorida': 'نوافلوریدا', 'polar': 'پلار',
      'tachi': 'تاچی', 'goldiran': 'گلدیران', 'bosch': 'بوش',
      'ferroli': 'فرولی', 'barrelli': 'بارلی', 'ariston': 'آریستون',
      'lambert': 'لامبرت', 'demrad': 'دمراد', 'italterm': 'ایتالترم',
      'deoterm': 'دئوترم', 'megaterm': 'مگاترم', 'chauffagekar': 'شوفاژکار',
      'eca': 'E.C.A', 'radiant': 'رادیانت', 'mars': 'مارس',
      'navien': 'ناوین', 'vaillant': 'وایلانت', 'biasi': 'بیاسی',
      'immergas': 'ایمرگاز', 'geomat': 'گئومات', 'mishen': 'میشن', 'garmiran': 'گرميران',
      'alexia': 'الکسیا', 'roca': 'روکا', 'class': 'کلاس',
      'alzan': 'آلزان', 'silveralzan': 'آلزان', 'nota': 'نوتا',
      'viessmann': 'ویسمن', 'demirdokum': 'دمیر دوکوم', 'amatis': 'آماتیس',
      'westen': 'وستن', 'baxi': 'باکسی', 'chappee': 'شاپه',
      'sgp': 'SGP', 'asl': 'ASL', 'vista': 'ویستا',
    };
    if (latinAliases.containsKey(latin)) return latinAliases[latin]!;
    var persian = normalized
        .replaceAll(RegExp(r'[a-z0-9]+'), ' ')
        .replaceAll(RegExp(r'[^آ-ی]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (persian.contains('مگاترم')) return 'مگاترم';
    if (persian.contains('ایران رادیاتور')) return 'ایران رادیاتور';
    if (persian.contains('اریستون')) return 'آریستون';
    if (persian.contains('الزان')) return 'آلزان';
    if (persian.contains('اماتیس')) return 'آماتیس';
    if (persian.contains('دمیردوکوم') || persian.contains('دمیر دوکوم')) return 'دمیر دوکوم';
    if (persian == 'پلاد') return 'پلار';
    return persian.isNotEmpty ? persian : normalized;
  }

  static bool _sameBrand(String a, String b) {
    final left = _brandKey(a), right = _brandKey(b);
    return left == right || (left.length > 2 && right.length > 2 &&
        (left.contains(right) || right.contains(left)));
  }

  static List<String> _stringList(dynamic value) =>
      value is List ? value.map((item) => item.toString()).toList() : const [];

  static String _normalize(String value) => value
      .trim()
      .toLowerCase()
      .replaceAll('ي', 'ی')
      .replaceAll('ك', 'ک')
      .replaceAll(RegExp(r'\s+'), '');
}
