import 'dart:math';
import '../../../core/database/app_database.dart';
import '../../../core/database/term_models.dart';
import 'exercise.dart';

class LessonGenerator {
  static List<Exercise> generate({
    required List<Term> lessonTerms,
    required List<Term> unitPool,
    int? seed,
  }) {
    final rng = seed != null ? Random(seed) : Random();
    final terms = List<Term>.from(lessonTerms)..shuffle(rng);
    if (terms.isEmpty) return const [];

    final exercises = <Exercise>[];
    final poolById = {for (final t in unitPool) t.id: t};

    List<Term> buildOptions(Term target, {int count = 4}) {
      final chosen = <int, Term>{target.id: target};

      // Prioritize confusableIds first
      for (final cid in parseConfusableIds(target.confusableIdsJson)) {
        if (chosen.length >= count) break;
        final candidate = poolById[cid];
        if (candidate != null && !chosen.containsKey(candidate.id)) {
          chosen[candidate.id] = candidate;
        }
      }

      // Fill remaining from same-unit pool
      final fallback = unitPool.where((t) => !chosen.containsKey(t.id)).toList()
        ..shuffle(rng);
      for (final candidate in fallback) {
        if (chosen.length >= count) break;
        chosen[candidate.id] = candidate;
      }

      final opts = chosen.values.toList()..shuffle(rng);
      return opts;
    }

    // 3x MCQ EN -> AR
    for (var i = 0; i < min(3, terms.length); i++) {
      final t = terms[i];
      exercises.add(McqEnToArExercise(targetTerm: t, options: buildOptions(t)));
    }

    // 2x MCQ AR -> EN
    for (var i = 3; i < min(5, terms.length); i++) {
      final t = terms[i];
      exercises.add(McqArToEnExercise(targetTerm: t, options: buildOptions(t)));
    }

    // 2x Listening drills
    for (var i = 5; i < min(7, terms.length); i++) {
      final t = terms[i];
      exercises.add(ListeningExercise(targetTerm: t, options: buildOptions(t)));
    }

    // 2x Word-Builder / Root Assembly (prefer terms with >= 2 roots)
    final multiRootTerms = terms
        .where((t) => RootPart.parseList(t.rootsJson).length >= 2)
        .toList();
    final builderTargets = <Term>[
      ...multiRootTerms.take(2),
      ...terms.skip(7).where((t) => !multiRootTerms.take(2).contains(t)),
    ].take(2).toList();

    final allParts = unitPool
        .expand((t) => RootPart.parseList(t.rootsJson))
        .toList()
      ..shuffle(rng);

    for (final t in builderTargets) {
      final correctParts = RootPart.parseList(t.rootsJson);
      final usedText = correctParts.map((p) => p.part).toSet();
      final distractors = <RootPart>[];
      for (final p in allParts) {
        if (distractors.length >= 2) break;
        if (!usedText.contains(p.part)) {
          usedText.add(p.part);
          distractors.add(p);
        }
      }
      final bank = [...correctParts, ...distractors]..shuffle(rng);
      exercises.add(
        RootBuilderExercise(
          targetTerm: t,
          correctParts: correctParts,
          shuffledBank: bank,
        ),
      );
    }

    // 1x Match Pairs (4 unique terms)
    final matchPairs = terms.take(min(4, terms.length)).toList();
    if (matchPairs.length >= 2) {
      exercises.add(MatchPairsExercise(targetTerm: matchPairs.first, pairs: matchPairs));
    }

    // 1x Cloze Context
    final clozeTarget = terms[min(8, terms.length - 1)];
    final regex = RegExp(RegExp.escape(clozeTarget.termEn), caseSensitive: false);
    final blanked = regex.hasMatch(clozeTarget.exampleEn)
        ? clozeTarget.exampleEn.replaceFirst(regex, '_____')
        : '${clozeTarget.exampleEn} (_____)';
    exercises.add(
      ClozeExercise(
        targetTerm: clozeTarget,
        blankedSentence: blanked,
        options: buildOptions(clozeTarget),
      ),
    );

    // 1x Type the Term
    final typeTarget = terms.last;
    exercises.add(TypeTermExercise(targetTerm: typeTarget));

    exercises.shuffle(rng);
    return exercises;
  }
}
