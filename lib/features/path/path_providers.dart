import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/database/app_database.dart';

final unitsStreamProvider = StreamProvider<List<Unit>>((ref) {
  return ref.watch(appDatabaseProvider).watchAllUnits();
});

final lessonsStreamProvider = StreamProvider<List<Lesson>>((ref) {
  return ref.watch(appDatabaseProvider).watchAllLessons();
});

final completionsStreamProvider = StreamProvider<List<LessonCompletion>>((ref) {
  return ref.watch(appDatabaseProvider).watchLessonCompletions();
});
