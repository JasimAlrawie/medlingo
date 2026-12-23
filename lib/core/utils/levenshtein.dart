enum SpellingMatch { exact, typoAllowed, wrong }

int levenshteinDistance(String a, String b) {
  if (a == b) return 0;
  if (a.isEmpty) return b.length;
  if (b.isEmpty) return a.length;

  var prev = List<int>.generate(b.length + 1, (i) => i);
  var curr = List<int>.filled(b.length + 1, 0);

  for (var i = 0; i < a.length; i++) {
    curr[0] = i + 1;
    for (var j = 0; j < b.length; j++) {
      final cost = a[i] == b[j] ? 0 : 1;
      curr[j + 1] = [
        curr[j] + 1,
        prev[j + 1] + 1,
        prev[j] + cost,
      ].reduce((x, y) => x < y ? x : y);
    }
    final tmp = prev;
    prev = curr;
    curr = tmp;
  }
  return prev[b.length];
}

SpellingMatch evaluateMedicalSpelling(String input, String target) {
  final normInput = input.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  final normTarget = target.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  if (normInput == normTarget) return SpellingMatch.exact;

  final dist = levenshteinDistance(normInput, normTarget);
  final allowed = normTarget.length >= 9 ? 2 : 1;
  return dist <= allowed ? SpellingMatch.typoAllowed : SpellingMatch.wrong;
}
