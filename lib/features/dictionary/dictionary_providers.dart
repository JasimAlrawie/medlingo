import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/database/app_database.dart';

final allTermsFutureProvider = FutureProvider<List<Term>>((ref) {
  return ref.watch(appDatabaseProvider).getAllTerms();
});

final customDecksStreamProvider = StreamProvider<List<CustomDeck>>((ref) {
  return ref.watch(appDatabaseProvider).watchCustomDecks();
});
