import 'package:drift/drift.dart';

class Units extends Table {
  IntColumn get id => integer()();
  TextColumn get titleEn => text()();
  TextColumn get titleAr => text()();
  TextColumn get descriptionEn => text()();
  TextColumn get descriptionAr => text()();
  TextColumn get colorHex => text()();
  TextColumn get iconKey => text()();
  IntColumn get sortOrder => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

class Lessons extends Table {
  IntColumn get id => integer()();
  IntColumn get unitId => integer().references(Units, #id)();
  TextColumn get titleEn => text()();
  TextColumn get titleAr => text()();
  IntColumn get sortOrder => integer()();
  BoolColumn get isBoss => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class Terms extends Table {
  IntColumn get id => integer()();
  IntColumn get unitId => integer().references(Units, #id)();
  IntColumn get lessonId => integer().references(Lessons, #id)();
  TextColumn get termEn => text()();
  TextColumn get termAr => text()();
  TextColumn get ipa => text()();
  TextColumn get syllables => text()();
  IntColumn get difficulty => integer()(); // 1, 2, or 3
  TextColumn get category => text()();
  TextColumn get rootsJson => text()();
  TextColumn get definitionEn => text()();
  TextColumn get definitionAr => text()();
  TextColumn get exampleEn => text()();
  TextColumn get exampleAr => text()();
  TextColumn get confusableIdsJson => text()();
  TextColumn get audioAsset => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class UserTermProgress extends Table {
  IntColumn get termId => integer().references(Terms, #id)();
  IntColumn get repetitions => integer().withDefault(const Constant(0))();
  RealColumn get easeFactor => real().withDefault(const Constant(2.5))();
  IntColumn get intervalDays => integer().withDefault(const Constant(0))();
  TextColumn get dueDate => text()(); // Local YYYY-MM-DD
  IntColumn get totalCorrect => integer().withDefault(const Constant(0))();
  IntColumn get totalWrong => integer().withDefault(const Constant(0))();
  IntColumn get consecutiveCorrect => integer().withDefault(const Constant(0))();
  BoolColumn get isBookmarked => boolean().withDefault(const Constant(false))();
  BoolColumn get isWeak => boolean().withDefault(const Constant(false))();
  DateTimeColumn get lastReviewedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {termId};
}

class LessonCompletions extends Table {
  IntColumn get lessonId => integer().references(Lessons, #id)();
  IntColumn get completionsCount => integer().withDefault(const Constant(0))();
  IntColumn get bestAccuracyPct => integer().withDefault(const Constant(0))();
  BoolColumn get isGold => boolean().withDefault(const Constant(false))();
  DateTimeColumn get firstCompletedAt => dateTime()();
  DateTimeColumn get lastCompletedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {lessonId};
}

class DailyActivity extends Table {
  TextColumn get dateKey => text()(); // Local YYYY-MM-DD
  IntColumn get xpEarned => integer().withDefault(const Constant(0))();
  IntColumn get lessonsCompleted => integer().withDefault(const Constant(0))();
  IntColumn get termsReviewed => integer().withDefault(const Constant(0))();
  BoolColumn get goalMet => boolean().withDefault(const Constant(false))();
  BoolColumn get usedFreeze => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {dateKey};
}

class CustomDecks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get colorHex => text().withDefault(const Constant('#0F766E'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class DeckTerms extends Table {
  IntColumn get deckId => integer().references(CustomDecks, #id, onDelete: KeyAction.cascade)();
  IntColumn get termId => integer().references(Terms, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column> get primaryKey => {deckId, termId};
}

class UserStats extends Table {
  IntColumn get id => integer()(); // Singleton row id = 1
  IntColumn get totalXp => integer().withDefault(const Constant(0))();
  IntColumn get gems => integer().withDefault(const Constant(100))();
  IntColumn get hearts => integer().withDefault(const Constant(5))();
  DateTimeColumn get lastHeartRefillAt => dateTime().nullable()();
  IntColumn get currentStreak => integer().withDefault(const Constant(0))();
  IntColumn get longestStreak => integer().withDefault(const Constant(0))();
  IntColumn get streakFreezes => integer().withDefault(const Constant(1))();
  TextColumn get lastStreakDate => text().nullable()();
  IntColumn get lastRepairMonth => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class DailyQuests extends Table {
  TextColumn get id => text()();
  TextColumn get dateKey => text()();
  TextColumn get type => text()();
  IntColumn get targetValue => integer()();
  IntColumn get currentValue => integer().withDefault(const Constant(0))();
  IntColumn get gemReward => integer()();
  BoolColumn get isClaimed => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class UnlockedBadges extends Table {
  TextColumn get badgeId => text()();
  DateTimeColumn get unlockedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {badgeId};
}
