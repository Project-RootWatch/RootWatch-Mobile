import 'package:flutter_test/flutter_test.dart';

import 'package:rootwatch_mobile/main.dart';

void main() {
  testWidgets('App shows the RootWatch brand and bottom nav', (WidgetTester tester) async {
    await tester.pumpWidget(const RootWatchApp());
    await tester.pump();

    expect(find.text('RootWatch'), findsOneWidget);
    expect(find.text('SOIL'), findsOneWidget);
    expect(find.text('WATER'), findsOneWidget);
  });
}
