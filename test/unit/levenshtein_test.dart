import 'package:flutter_test/flutter_test.dart';
import 'package:medlingo_ar/core/utils/levenshtein.dart';

void main() {
  group('Levenshtein medical spelling', () {
    test('Exact match ignores case and outer whitespace', () {
      expect(
        evaluateMedicalSpelling('  Bradycardia ', 'bradycardia'),
        SpellingMatch.exact,
      );
    });

    test('Single typo on long term returns typoAllowed', () {
      expect(
        evaluateMedicalSpelling('bradicardia', 'bradycardia'),
        SpellingMatch.typoAllowed,
      );
    });

    test('Completely wrong term returns wrong', () {
      expect(
        evaluateMedicalSpelling('pneumonia', 'bradycardia'),
        SpellingMatch.wrong,
      );
    });
  });
}
