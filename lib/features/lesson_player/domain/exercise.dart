import '../../../core/database/app_database.dart';
import '../../../core/database/term_models.dart';

sealed class Exercise {
  const Exercise({required this.targetTerm});
  final Term targetTerm;
}

class McqEnToArExercise extends Exercise {
  const McqEnToArExercise({
    required super.targetTerm,
    required this.options,
  });
  final List<Term> options;
}

class McqArToEnExercise extends Exercise {
  const McqArToEnExercise({
    required super.targetTerm,
    required this.options,
  });
  final List<Term> options;
}

class ListeningExercise extends Exercise {
  const ListeningExercise({
    required super.targetTerm,
    required this.options,
  });
  final List<Term> options;
}

class RootBuilderExercise extends Exercise {
  const RootBuilderExercise({
    required super.targetTerm,
    required this.correctParts,
    required this.shuffledBank,
  });
  final List<RootPart> correctParts;
  final List<RootPart> shuffledBank;
}

class MatchPairsExercise extends Exercise {
  const MatchPairsExercise({
    required super.targetTerm,
    required this.pairs,
  });
  final List<Term> pairs;
}

class ClozeExercise extends Exercise {
  const ClozeExercise({
    required super.targetTerm,
    required this.blankedSentence,
    required this.options,
  });
  final String blankedSentence;
  final List<Term> options;
}

class TypeTermExercise extends Exercise {
  const TypeTermExercise({required super.targetTerm});
}
