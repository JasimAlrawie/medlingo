import 'dart:convert';
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../database/app_database.dart';

class BackupService {
  BackupService(this._db);

  final AppDatabase _db;

  Future<String> exportProgressJson() async {
    final stats = await _db.ensureUserStats();
    final progress = await _db.select(_db.userTermProgress).get();
    final completions = await _db.select(_db.lessonCompletions).get();
    final activity = await _db.select(_db.dailyActivity).get();
    final badges = await _db.select(_db.unlockedBadges).get();

    final payload = {
      'backupVersion': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'userStats': stats.toJson(),
      'userTermProgress': progress.map((e) => e.toJson()).toList(),
      'lessonCompletions': completions.map((e) => e.toJson()).toList(),
      'dailyActivity': activity.map((e) => e.toJson()).toList(),
      'unlockedBadges': badges.map((e) => e.toJson()).toList(),
    };

    final jsonStr = const JsonEncoder.withIndent('  ').convert(payload);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/medlingo_ar_backup.json');
    await file.writeAsString(jsonStr, flush: true);

    await Share.shareXFiles(
      [XFile(file.path)],
      subject: 'MedLingo AR Progress Backup',
    );
    return file.path;
  }

  Future<bool> importProgressJson() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (result == null || result.files.single.path == null) return false;

    final file = File(result.files.single.path!);
    final raw = await file.readAsString();
    final map = jsonDecode(raw) as Map<String, dynamic>;

    await _db.transaction(() async {
      if (map['userStats'] is Map<String, dynamic>) {
        final s = UserStat.fromJson(map['userStats'] as Map<String, dynamic>);
        await _db.into(_db.userStats).insertOnConflictUpdate(s.toCompanion(false));
      }
      if (map['userTermProgress'] is List<dynamic>) {
        for (final item in map['userTermProgress'] as List<dynamic>) {
          final p = UserTermProgressData.fromJson(item as Map<String, dynamic>);
          await _db
              .into(_db.userTermProgress)
              .insert(p.toCompanion(false), mode: InsertMode.insertOrReplace);
        }
      }
      if (map['lessonCompletions'] is List<dynamic>) {
        for (final item in map['lessonCompletions'] as List<dynamic>) {
          final c = LessonCompletion.fromJson(item as Map<String, dynamic>);
          await _db
              .into(_db.lessonCompletions)
              .insert(c.toCompanion(false), mode: InsertMode.insertOrReplace);
        }
      }
      if (map['dailyActivity'] is List<dynamic>) {
        for (final item in map['dailyActivity'] as List<dynamic>) {
          final a = DailyActivityData.fromJson(item as Map<String, dynamic>);
          await _db
              .into(_db.dailyActivity)
              .insert(a.toCompanion(false), mode: InsertMode.insertOrReplace);
        }
      }
      if (map['unlockedBadges'] is List<dynamic>) {
        for (final item in map['unlockedBadges'] as List<dynamic>) {
          final b = UnlockedBadge.fromJson(item as Map<String, dynamic>);
          await _db
              .into(_db.unlockedBadges)
              .insert(b.toCompanion(false), mode: InsertMode.insertOrReplace);
        }
      }
    });
    return true;
  }
}

final backupServiceProvider = Provider<BackupService>((ref) {
  return BackupService(ref.watch(appDatabaseProvider));
});
