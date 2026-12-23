import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/database/app_database.dart';
import '../../core/utils/date_utils.dart';

final allProgressProvider = StreamProvider<List<UserTermProgressData>>((ref) {
  return ref.watch(appDatabaseProvider).watchAllProgress();
});

final dueTermsCountProvider = Provider<int>((ref) {
  final progress = ref.watch(allProgressProvider).valueOrNull ?? const [];
  final today = toLocalDateKey(DateTime.now());
  return progress.where((p) => p.dueDate.compareTo(today) <= 0).length;
});

final weakTermsCountProvider = Provider<int>((ref) {
  final progress = ref.watch(allProgressProvider).valueOrNull ?? const [];
  return progress.where((p) => p.isWeak).length;
});
