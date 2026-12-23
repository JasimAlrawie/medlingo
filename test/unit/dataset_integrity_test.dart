import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('medical_terms_1000.json passes full integrity validation', () {
    final file = File('assets/data/medical_terms_1000.json');
    expect(file.existsSync(), isTrue);

    final map = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    final units = map['units'] as List<dynamic>;
    final lessons = map['lessons'] as List<dynamic>;
    final terms = map['terms'] as List<dynamic>;

    expect(units.length, 10);
    expect(lessons.length, 100);
    expect(terms.length, 1000);

    final unitIds = units.map((u) => (u as Map)['id'] as int).toSet();
    final lessonIds = lessons.map((l) => (l as Map)['id'] as int).toSet();
    final termIds = <int>{};
    const validRootTypes = {'prefix', 'root', 'suffix', 'combining_form'};

    for (final raw in terms) {
      final t = raw as Map<String, dynamic>;
      final id = t['id'] as int;
      expect(termIds.add(id), isTrue, reason: 'Duplicate term id $id');
      expect(unitIds.contains(t['unitId']), isTrue);
      expect(lessonIds.contains(t['lessonId']), isTrue);

      for (final field in [
        'termEn',
        'termAr',
        'definitionEn',
        'definitionAr',
        'exampleEn',
        'exampleAr',
      ]) {
        expect((t[field] as String).trim().isNotEmpty, isTrue,
            reason: 'Empty $field in term $id');
      }

      final roots = t['roots'] as List<dynamic>;
      expect(roots.isNotEmpty, isTrue);
      for (final r in roots) {
        final type = (r as Map<String, dynamic>)['type'] as String;
        expect(validRootTypes.contains(type), isTrue);
      }
    }

    for (final raw in terms) {
      final t = raw as Map<String, dynamic>;
      final id = t['id'] as int;
      final conf = t['confusableIds'] as List<dynamic>;
      for (final c in conf) {
        final cid = (c as num).toInt();
        expect(cid != id, isTrue, reason: 'Self confusable in term $id');
        expect(termIds.contains(cid), isTrue,
            reason: 'Missing confusableId $cid in term $id');
      }
    }
  });
}
