import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_sofia_app/main.dart';

void main() {
  testWidgets('chat app uses the Chrome layout', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.byTooltip('Close chat'), findsOneWidget);
    expect(find.text('AMC App'), findsOneWidget);
    expect(find.text('Hello! Welcome to the AMC app.'), findsOneWidget);
    expect(find.text('Type a message'), findsOneWidget);

    await tester.tap(find.byTooltip('Close chat'));
    await tester.pump();

    expect(find.byTooltip('Open chat'), findsOneWidget);
  });
}
