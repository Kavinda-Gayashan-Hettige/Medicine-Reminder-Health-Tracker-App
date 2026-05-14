import 'package:flutter_test/flutter_test.dart';

import 'package:medicine_tracker_app/main.dart';

void main() {
  testWidgets('Startup error screen renders useful recovery message',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const StartupErrorApp(error: 'Firebase connection failed'),
    );

    expect(find.text('Medicine Tracker start karanna bari una'), findsOneWidget);
    expect(find.text('Firebase connection failed'), findsOneWidget);
  });
}
