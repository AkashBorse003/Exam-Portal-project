import 'package:flutter_test/flutter_test.dart';
import 'package:examportal/app.dart';

void main() {
  testWidgets('application shell builds', (tester) async {
    await tester.pumpWidget(const ExamPortalApp());
    expect(find.byType(ExamPortalApp), findsOneWidget);
  });
}
