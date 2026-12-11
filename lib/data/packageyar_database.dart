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
    final match = brands.where((item) => item['name'] == brand);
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
      final entryBrand = (entry['brand'] ?? '').toString();
      if (brand != 'همه' && entryBrand != brand) return false;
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

  static List<String> _stringList(dynamic value) =>
      value is List ? value.map((item) => item.toString()).toList() : const [];

  static String _normalize(String value) => value
      .trim()
      .toLowerCase()
      .replaceAll('ي', 'ی')
      .replaceAll('ك', 'ک')
      .replaceAll(RegExp(r'\\s+'), '');
}
