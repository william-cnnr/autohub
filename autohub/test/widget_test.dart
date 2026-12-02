import 'package:flutter_test/flutter_test.dart';

import 'package:autohub/main.dart';

void main() {
  testWidgets('AutoHub app loads successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const AutoHubApp());

    expect(find.text('AutoHub'), findsOneWidget);
    expect(find.text('Temukan mobil impianmu 🚗'), findsOneWidget);
  });
}