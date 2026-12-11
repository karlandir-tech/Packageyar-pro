import 'dart:convert';
import 'package:flutter/services.dart';

/// Offline-first read-only database bundled with the application.
class PackageYarDatabase {
  PackageYarDatabase._({
    required this.brands,
    required this.errors,
    required this.guides,
    required this.articles,
  });

  final List<Map<String, dynamic>> brands;
  final List<Map<String, dynamic>> errors;
  final List<Map<String, dynamic>> guides;
  final List<Map<String, dynamic>> articles;

  static Future<PackageYarDatabase>? _instance;

  static Future<PackageYarDatabase> load() {
    return _instance ??= _load();
  }

  static Future<PackageYarDatabase> _load() async {
    final values = await Future.wait([
      rootBundle.loadString('assets/database/brands_models.fa.json'),
      rootBundle.loadString('assets/database/error_codes.fa.json'),
      rootBundle.loadString('assets/database/repair_guides.fa.json'),
      rootBundle.loadString('assets/database/reference_articles.fa.json'),
    ]);

    final brandJson = jsonDecode(values[0]) as Map<String, dynamic>;
    final errorJson = jsonDecode(values[1]) as Map<String, dynamic>;
    final guideJson = jsonDecode(values[2]) as Map<String, dynamic>;
    final articleJson = jsonDecode(values[3]) as Map<String, dynamic>;

    return PackageYarDatabase._(
      brands: _maps(brandJson['brands']),
      errors: _maps(errorJson['entries']),
      guides: _maps(guideJson['guides']),
      articles: _maps(articleJson['articles']),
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
    final match = brands.where((item) => _sameBrand(item['name']?.toString() ?? '', brand));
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
    if (q.isEmpty && brand == 'همه') return const [];
    return errors.where((entry) {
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

  List<Map<String, dynamic>> searchArticles({String query = '', String category = ''}) {
    final q = _normalize(query);
    return articles.where((article) {
      if (category.isNotEmpty && article['category'] != category) return false;
      if (q.isEmpty) return true;
      final text = [article['title'], article['brief'], article['content'], article['category']]
          .map((value) => value?.toString() ?? '').join(' ');
      return _normalize(text).contains(q);
    }).toList(growable: false);
  }

  static bool _sameBrand(String a, String b) {
    final left = _normalize(a), right = _normalize(b);
    return left == right || left.startsWith(right) || right.startsWith(left);
  }

  static List<String> _stringList(dynamic value) =>
      value is List ? value.map((item) => item.toString()).toList() : const [];

  static String _normalize(String value) => value
      .trim()
      .toLowerCase()
      .replaceAll('ي', 'ی')
      .replaceAll('ك', 'ک')
      .replaceAll(RegExp(r'\\s+'), '');
}
