import 'package:flutter_test/flutter_test.dart';
import 'package:examportal/app.dart';

void main() {
  testWidgets('Exam Portal application builds', (WidgetTester tester) async {
    await tester.pumpWidget(const ExamPortalApp());
    await tester.pump();
    expect(find.byType(ExamPortalApp), findsOneWidget);
  });
}
