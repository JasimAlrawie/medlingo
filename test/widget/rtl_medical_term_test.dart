import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medlingo_ar/core/widgets/ltr_medical_text.dart';

void main() {
  testWidgets('LtrMedicalText enforces LTR inside RTL Arabic context',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: Center(
              child: LtrMedicalText('brady-'),
            ),
          ),
        ),
      ),
    );

    final dirFinder = find.ancestor(
      of: find.text('brady-'),
      matching: find.byType(Directionality),
    );
    final dirWidget = tester.widget<Directionality>(dirFinder.first);
    expect(dirWidget.textDirection, TextDirection.ltr);
  });
}
