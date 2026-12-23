import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:flutter/services.dart';
import '../constants/app_constants.dart';
import '../services/prefs_service.dart';
import 'app_database.dart';

class DatabaseSeeder {
  DatabaseSeeder(this._db, this._prefs);

  final AppDatabase _db;
  final PrefsService _prefs;

  Future<void> seedIfNeeded() async {
    final raw = await rootBundle.loadString(AppConstants.datasetAssetPath);
    final map = jsonDecode(raw) as Map<String, dynamic>;
    final schemaVersion = (map['schemaVersion'] as num).toInt();
    final seededVersion = _prefs.seededSchemaVersion;

    if (seededVersion >= schemaVersion) {
      await _db.ensureUserStats();
      return;
    }

    final unitsJson = map['units'] as List<dynamic>;
    final lessonsJson = map['lessons'] as List<dynamic>;
    final termsJson = map['terms'] as List<dynamic>;

    await _db.transaction(() async {
      await _db.batch((batch) {
        batch.insertAll(
          _db.units,
          unitsJson.map((e) {
            final u = e as Map<String, dynamic>;
            return UnitsCompanion.insert(
              id: Value((u['id'] as num).toInt()),
              titleEn: u['titleEn'] as String,
              titleAr: u['titleAr'] as String,
              descriptionEn: u['descriptionEn'] as String,
              descriptionAr: u['descriptionAr'] as String,
              colorHex: u['colorHex'] as String,
              iconKey: u['iconKey'] as String,
              sortOrder: (u['sortOrder'] as num).toInt(),
            );
          }).toList(),
          mode: InsertMode.insertOrReplace,
        );

        batch.insertAll(
          _db.lessons,
          lessonsJson.map((e) {
            final l = e as Map<String, dynamic>;
            return LessonsCompanion.insert(
              id: Value((l['id'] as num).toInt()),
              unitId: (l['unitId'] as num).toInt(),
              titleEn: l['titleEn'] as String,
              titleAr: l['titleAr'] as String,
              sortOrder: (l['sortOrder'] as num).toInt(),
              isBoss: Value(l['isBoss'] as bool? ?? false),
            );
          }).toList(),
          mode: InsertMode.insertOrReplace,
        );

        batch.insertAll(
          _db.terms,
          termsJson.map((e) {
            final t = e as Map<String, dynamic>;
            return TermsCompanion.insert(
              id: Value((t['id'] as num).toInt()),
              unitId: (t['unitId'] as num).toInt(),
              lessonId: (t['lessonId'] as num).toInt(),
              termEn: t['termEn'] as String,
              termAr: t['termAr'] as String,
              ipa: t['ipa'] as String,
              syllables: t['syllables'] as String,
              difficulty: (t['difficulty'] as num).toInt(),
              category: t['category'] as String,
              rootsJson: jsonEncode(t['roots']),
              definitionEn: t['definitionEn'] as String,
              definitionAr: t['definitionAr'] as String,
              exampleEn: t['exampleEn'] as String,
              exampleAr: t['exampleAr'] as String,
              confusableIdsJson: jsonEncode(t['confusableIds']),
              audioAsset: Value(t['audioAsset'] as String?),
            );
          }).toList(),
          mode: InsertMode.insertOrReplace,
        );
      });

      await _db.ensureUserStats();
    });

    await _prefs.setSeededSchemaVersion(schemaVersion);
  }
}
