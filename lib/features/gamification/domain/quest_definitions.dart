class QuestDefinition {
  const QuestDefinition({
    required this.type,
    required this.targetValue,
    required this.gemReward,
    required this.titleEn,
    required this.titleAr,
  });

  final String type;
  final int targetValue;
  final int gemReward;
  final String titleEn;
  final String titleAr;

  static const List<QuestDefinition> dailyTemplates = [
    QuestDefinition(
      type: 'xp',
      targetValue: 30,
      gemReward: 20,
      titleEn: 'Earn 30 XP today',
      titleAr: 'اجمع 30 نقطة خبرة اليوم',
    ),
    QuestDefinition(
      type: 'srs_review',
      targetValue: 10,
      gemReward: 25,
      titleEn: 'Review 10 flashcards',
      titleAr: 'راجع 10 بطاقات ذكية',
    ),
    QuestDefinition(
      type: 'listening',
      targetValue: 2,
      gemReward: 20,
      titleEn: 'Complete 2 listening drills',
      titleAr: 'أكمل تمرينين للاستماع',
    ),
  ];
}

class BadgeDefinition {
  const BadgeDefinition({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    required this.subtitleEn,
    required this.subtitleAr,
    required this.iconKey,
  });

  final String id;
  final String titleEn;
  final String titleAr;
  final String subtitleEn;
  final String subtitleAr;
  final String iconKey;

  static const List<BadgeDefinition> all = [
    BadgeDefinition(
      id: 'first_lesson',
      titleEn: 'First Steps',
      titleAr: 'الخطوة الأولى',
      subtitleEn: 'Complete your first lesson',
      subtitleAr: 'أكمل درسك الأول',
      iconKey: 'school',
    ),
    BadgeDefinition(
      id: 'streak_7',
      titleEn: '7-Day Streak',
      titleAr: 'سلسلة 7 أيام',
      subtitleEn: 'Study 7 days in a row',
      subtitleAr: 'ادرس 7 أيام متتالية',
      iconKey: 'local_fire_department',
    ),
    BadgeDefinition(
      id: 'streak_30',
      titleEn: 'Monthly Habit',
      titleAr: 'عادة شهرية',
      subtitleEn: 'Study 30 days in a row',
      subtitleAr: 'ادرس 30 يوماً متتالية',
      iconKey: 'workspace_premium',
    ),
    BadgeDefinition(
      id: 'xp_500',
      titleEn: 'Scholar 500',
      titleAr: 'متعلم نشط 500',
      subtitleEn: 'Reach 500 total XP',
      subtitleAr: 'اجمع 500 نقطة خبرة',
      iconKey: 'stars',
    ),
    BadgeDefinition(
      id: 'master_100',
      titleEn: 'Centurion',
      titleAr: 'مئة مصطلح',
      subtitleEn: 'Master 100 medical terms',
      subtitleAr: 'أتقن 100 مصطلح طبي',
      iconKey: 'verified',
    ),
    BadgeDefinition(
      id: 'perfect_lesson',
      titleEn: 'Perfectionist',
      titleAr: 'بلا أخطاء',
      subtitleEn: 'Finish a lesson with 100%',
      subtitleAr: 'أنهِ درساً بدقة 100%',
      iconKey: 'military_tech',
    ),
  ];
}
