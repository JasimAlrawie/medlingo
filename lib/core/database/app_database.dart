import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../utils/date_utils.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [
  Units,
  Lessons,
  Terms,
  UserTermProgress,
  LessonCompletions,
  DailyActivity,
  CustomDecks,
  DeckTerms,
  UserStats,
  DailyQuests,
  UnlockedBadges,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_terms_unit ON terms(unit_id);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_terms_lesson ON terms(lesson_id);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_terms_en ON terms(term_en COLLATE NOCASE);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_terms_ar ON terms(term_ar);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_progress_due ON user_term_progress(due_date);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_progress_weak ON user_term_progress(is_weak);',
          );
          await into(userStats).insert(
            UserStatsCompanion.insert(
              id: const Value(1),
              totalXp: const Value(0),
              gems: const Value(100),
              hearts: const Value(5),
              currentStreak: const Value(0),
              longestStreak: const Value(0),
              streakFreezes: const Value(1),
            ),
            mode: InsertMode.insertOrIgnore,
          );
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON;');
        },
      );

  // Singleton UserStats
  Future<UserStat> ensureUserStats() async {
    final existing = await (select(userStats)..where((t) => t.id.equals(1))).getSingleOrNull();
    if (existing != null) return existing;
    await into(userStats).insert(
      UserStatsCompanion.insert(id: const Value(1)),
      mode: InsertMode.insertOrIgnore,
    );
    return (select(userStats)..where((t) => t.id.equals(1))).getSingle();
  }

  Stream<UserStat> watchUserStats() =>
      (select(userStats)..where((t) => t.id.equals(1))).watchSingle();

  // Units & Lessons
  Future<List<Unit>> getAllUnits() =>
      (select(units)..orderBy([(t) => OrderingTerm.asc(t.sortOrder)])).get();

  Stream<List<Unit>> watchAllUnits() =>
      (select(units)..orderBy([(t) => OrderingTerm.asc(t.sortOrder)])).watch();

  Future<List<Lesson>> getLessonsForUnit(int unitId) =>
      (select(lessons)
            ..where((t) => t.unitId.equals(unitId))
            ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
          .get();

  Stream<List<Lesson>> watchAllLessons() =>
      (select(lessons)..orderBy([(t) => OrderingTerm.asc(t.id)])).watch();

  Future<Lesson?> getLessonById(int id) =>
      (select(lessons)..where((t) => t.id.equals(id))).getSingleOrNull();

  // Terms
  Future<List<Term>> getAllTerms() =>
      (select(terms)..orderBy([(t) => OrderingTerm.asc(t.id)])).get();

  Future<List<Term>> getTermsForLesson(int lessonId) =>
      (select(terms)
            ..where((t) => t.lessonId.equals(lessonId))
            ..orderBy([(t) => OrderingTerm.asc(t.id)]))
          .get();

  Future<List<Term>> getTermsForUnit(int unitId) =>
      (select(terms)
            ..where((t) => t.unitId.equals(unitId))
            ..orderBy([(t) => OrderingTerm.asc(t.id)]))
          .get();

  Future<Term?> getTermById(int id) =>
      (select(terms)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<List<Term>> getTermsByIds(List<int> ids) {
    if (ids.isEmpty) return Future.value(const []);
    return (select(terms)..where((t) => t.id.isIn(ids))).get();
  }

  // Lesson Completions
  Stream<List<LessonCompletion>> watchLessonCompletions() =>
      select(lessonCompletions).watch();

  Future<List<LessonCompletion>> getAllLessonCompletions() =>
      select(lessonCompletions).get();

  // Progress
  Stream<List<UserTermProgressData>> watchAllProgress() =>
      select(userTermProgress).watch();

  Future<UserTermProgressData?> getProgressForTerm(int termId) =>
      (select(userTermProgress)..where((t) => t.termId.equals(termId))).getSingleOrNull();

  Future<List<UserTermProgressData>> getDueProgress(DateTime now) {
    final today = toLocalDateKey(now);
    return (select(userTermProgress)
          ..where((t) => t.dueDate.isSmallerOrEqualValue(today)))
        .get();
  }

  Future<List<UserTermProgressData>> getWeakProgress() =>
      (select(userTermProgress)..where((t) => t.isWeak.equals(true))).get();

  Future<void> toggleBookmark(int termId) async {
    final existing = await getProgressForTerm(termId);
    if (existing == null) {
      await into(userTermProgress).insert(
        UserTermProgressCompanion.insert(
          termId: Value(termId),
          dueDate: toLocalDateKey(DateTime.now()),
          isBookmarked: const Value(true),
        ),
      );
    } else {
      await (update(userTermProgress)..where((t) => t.termId.equals(termId))).write(
        UserTermProgressCompanion(isBookmarked: Value(!existing.isBookmarked)),
      );
    }
  }

  // Daily Activity
  Future<DailyActivityData?> getActivityForDate(String dateKey) =>
      (select(dailyActivity)..where((t) => t.dateKey.equals(dateKey))).getSingleOrNull();

  Stream<DailyActivityData?> watchTodayActivity() {
    final today = toLocalDateKey(DateTime.now());
    return (select(dailyActivity)..where((t) => t.dateKey.equals(today)))
        .watchSingleOrNull();
  }

  Future<List<DailyActivityData>> getAllActivity() =>
      (select(dailyActivity)..orderBy([(t) => OrderingTerm.asc(t.dateKey)])).get();

  Stream<List<DailyActivityData>> watchRecentActivity({int days = 84}) {
    final cutoff = toLocalDateKey(DateTime.now().subtract(Duration(days: days)));
    return (select(dailyActivity)
          ..where((t) => t.dateKey.isBiggerOrEqualValue(cutoff))
          ..orderBy([(t) => OrderingTerm.asc(t.dateKey)]))
        .watch();
  }

  // Custom Decks
  Stream<List<CustomDeck>> watchCustomDecks() =>
      (select(customDecks)..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).watch();

  Future<int> createCustomDeck(String name, {String colorHex = '#0F766E'}) =>
      into(customDecks).insert(
        CustomDecksCompanion.insert(name: name, colorHex: Value(colorHex)),
      );

  Future<void> deleteCustomDeck(int deckId) =>
      (delete(customDecks)..where((t) => t.id.equals(deckId))).go();

  Future<void> addTermToDeck(int deckId, int termId) => into(deckTerms).insert(
        DeckTermsCompanion.insert(deckId: deckId, termId: termId),
        mode: InsertMode.insertOrIgnore,
      );

  Future<void> removeTermFromDeck(int deckId, int termId) =>
      (delete(deckTerms)
            ..where((t) => t.deckId.equals(deckId) & t.termId.equals(termId)))
          .go();

  Stream<List<DeckTerm>> watchDeckTerms(int deckId) =>
      (select(deckTerms)..where((t) => t.deckId.equals(deckId))).watch();

  // Quests & Badges
  Stream<List<DailyQuest>> watchQuestsForDate(String dateKey) =>
      (select(dailyQuests)..where((t) => t.dateKey.equals(dateKey))).watch();

  Stream<List<UnlockedBadge>> watchUnlockedBadges() =>
      select(unlockedBadges).watch();
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'medlingo_ar.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
