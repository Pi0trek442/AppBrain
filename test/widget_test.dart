import 'package:flutter_test/flutter_test.dart';
import '../lib/main.dart';

void main() {
  testWidgets('App builds', (WidgetTester tester) async {
    await tester.pumpWidget(const MemoLabApp());
    await tester.pumpAndSettle();

    expect(find.text('Brain'), findsOneWidget);
  });
}
