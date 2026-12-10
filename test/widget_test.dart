import 'package:flutter_test/flutter_test.dart';
import 'package:assignment_2/main.dart';

void main() {
  testWidgets('CampusFlow opens on Dashboard', (WidgetTester tester) async {
    await tester.pumpWidget(const CampusFlowApp());
    await tester.pumpAndSettle();

    expect(find.text('CampusFlow'), findsOneWidget);
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Assignments'), findsWidgets);
    expect(find.text('Calendar'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });
}
