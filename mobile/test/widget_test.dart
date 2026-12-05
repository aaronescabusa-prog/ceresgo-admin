import 'package:ceresgo_mobile/core/widgets/app_logo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('brand logo renders the wordmark', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(child: AppLogo()),
        ),
      ),
    );

    expect(find.text('CeresGo'), findsOneWidget);
    expect(find.text('BOHOL · PASSENGER'), findsOneWidget);
    expect(find.byIcon(Icons.directions_bus_filled_rounded), findsOneWidget);
  });
}
